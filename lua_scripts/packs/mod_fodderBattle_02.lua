local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/fodderBattle/mapView/mapComponent/route/MarchRouteCpt",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
PathTargetBuilder=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetBuilder"
POINT={
"circle_green",
"circle_yellow"
}
LINE={
"line_green",
"line_yellow"
}
function ctor(a,b)super.ctor(a,b)a:initData(b)end
function createInstance(a)
local b=a.color or 1
if a.isPoint then
return CCSprite:createWithSpriteFrameName(POINT[b]..".png")
else
return CCSprite:createWithSpriteFrameName(LINE[b]..".png")
end
end
function initData(a,b)
a.pos1=b.pos1
a.pos2=b.pos2
a.color=b.color or 1
a.pathIndex=b.pathIndex or 1
if b.isPoint then
a.isPoint=true
a:setAnchorPoint(ccp(0.5,0.5))
a:setPosition(a.pos1)
return
else
a:setAnchorPoint(ccp(0,0))
end
a.l=b.l or 0
a.index=b.index or 1
a.a=math.atan2(a.pos2 .y-a.pos1 .y,a.pos2 .x-a.pos1 .x)
a:setRotation(90-a.a/math.pi*180)
a:calPos()
a:setPosition(a.pos[1])
end
function calPos(a)
a.pos={}
local b=10
local c=4
for d=1,4 do
local e=a.pos1 .x-c/2*math.sin(a.a)+((a.index-1)+(d-1)/2)*b*math.cos(a.a)
local f=a.pos1 .y+c/2*math.cos(a.a)+((a.index-1)+(d-1)/2)*b*math.sin(a.a)
a.pos[d]=ccp(e,f)
end
for g=1,4 do
local h,i=a.pos[g].x,a.pos[g].y
if math.sqrt((h-a.pos1 .x)^2+(i-a.pos1 .y)^2)-a.l>-2 then
local j=g>1 and g-1 or 1
for k=g,4 do
a.pos[k]=a.pos[j]
end
break
end
end
end
function updatePos(a,b)
if not a.isPoint then
a:setPosition(a.pos[b])
end
end
_B(_M,"resetRoute",6089,"_rebuildPath",4713,"_calcDuration",6289,"startRoute",4990,"_runNext",7729,"stop",2067)
function dispose(a)a:stop()end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/MarchRouteManager",function(...) module(...,seeall("lib.Class"),_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
MarchRouteCpt=_RM"fodderBattle.mapView.mapComponent.route.MarchRouteCpt"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function ctor(a,b)
super.ctor(a)
a:addResCache()
b=b or{}
a.proxy=SuperMapMapProxy:ins()
a.parent=b.parent
a.mapIns=b.mapIns
a.batchRouteNode=nil
a.activeRoutes={}
a.timer=g.timerManager:addTimer(5/g.uiEffectUtil.FrameRate,a.onTimer,nil,0,a)
a:initBatchRouteNode()
a:regNote()
end
function addResCache(a)
g.assetManager:addSpriteFrame(string.format("%s%s",g.resPathConst.superMapPath,"tileRoute/tileRoute"))
g.assetManager:loadRes("common/fodderBattle_xingjun_yellow")
g.assetManager:loadRes("common/fodderBattle_xingjun_green")
end
function removeResCache(a)
g.assetManager:removeSpriteFrame(string.format("%s%s",g.resPathConst.superMapPath,"tileRoute/tileRoute"))
g.assetManager:removeRes("common/fodderBattle_xingjun_yellow")
g.assetManager:removeRes("common/fodderBattle_xingjun_green")
end
function initBatchRouteNode(a)
if not a.parent then return end
a.batchRouteNode=CCSpriteBatchNode:create("tiledMap/tileRoute/tileRoute.pvr.ccz",1000)
if a.batchRouteNode then
local b=1
if a.mapIns and a.mapIns:getMap()then
b=a.mapIns:getMap():getTileMaxZOrder()+(g.superMapFodderConst and g.superMapFodderConst.ITEM_ZORDR_LV and g.superMapFodderConst.ITEM_ZORDR_LV.route or 20001)
end
a.batchRouteNode:setZOrder(b)
a.parent:addChild(a.batchRouteNode)
a.panel_effect=Layout:create()
a.parent:addChild(a.panel_effect)
a.panel_effect:setZOrder(b+1)
a.goalEffect1=g.uiEffectUtil:playArmature("fodderBattle_xingjun_green","fodderBattle_xingjun_green",ccp(0,0),0,a.panel_effect,1)
a.goalEffect2=g.uiEffectUtil:playArmature("fodderBattle_xingjun_yellow","fodderBattle_xingjun_yellow",ccp(0,0),0,a.panel_effect,2)
a.goalEffect1:setVisible(false)
a.goalEffect2:setVisible(false)
end
end
function onTimer(a)
if not a.batchRouteNode then
g.timerManager:removeTimer(a.timer)
return
end
a.count=(a.count or 0)%4+1
for b,c in pairs(a.activeRoutes)do
for d,e in pairs(c.curRoute or{})do
e:updatePos(a.count)
end
for f,h in pairs(c.previewRoute or{})do
h:updatePos(a.count)
end
end
end
function createCurrentRoute(a,b,c,d)
if not b or not c then
print("Warning: Invalid parameters for createCurrentRoute")
return nil
end
local e=d
a:ensureUidEntry(b)
if a.activeRoutes[b].curRoute then
a:removeCurrentRoute(b)
end
local f=a.activeRoutes[b].curRoute
local g=#c-1
for h=e,g do
local i=c[h]
local j=c[h+1]
local k=math.sqrt((i.x-j.x)^2+(i.y-j.y)^2)
local l=math.floor(k/10)
for m=1,l,2 do
local n=MarchRouteCpt:new({pos1=c[h],pos2=c[h+1],l=k,index=m,pathIndex=h})
if a.batchRouteNode then
a.batchRouteNode:addChild(n,1)
table.insert(f,n)
end
end
local o=MarchRouteCpt:new({pos1=c[h],pos2=c[h+1],isPoint=true,pathIndex=h})
if a.batchRouteNode then
a.batchRouteNode:addChild(o,2)
table.insert(f,o)
end
end
local p=MarchRouteCpt:new({pos1=c[#c],pos2=c[#c],isPoint=true,pathIndex=#c-1})
if a.batchRouteNode then
a.batchRouteNode:addChild(p,2)
table.insert(f,p)
end
a.goalEffect1:setVisible(true)
a.goalEffect1:setPosition(c[#c])
end
function createPreviewRoute(a,b,c,d)
if not b or not c then
print("Warning: Invalid parameters for createPreviewRoute")
return nil
end
d=d or{}
a:ensureUidEntry(b)
a.activeRoutes[b].lastPreviewCoor=c[#c]
a.activeRoutes[b].lastPreviewCoorCartId=d.cartId
if a.activeRoutes[b].previewRoute then
a:removePreviewRoute(b)
end
local e=a.activeRoutes[b].previewRoute
local f={}
for h,i in ipairsByKey(c)do
table.insert(f,a.userEntitySystem:_coorIdToWorldPos(g.tiledUtil:simplreCoorToKey(i.coor)))
end
local j=#f-1
for k=1,j do
local l=f[k]
local m=f[k+1]
local n=math.sqrt((l.x-m.x)^2+(l.y-m.y)^2)
local o=math.floor(n/10)
for p=1,o,2 do
local q=MarchRouteCpt:new({pos1=f[k],pos2=f[k+1],l=n,index=p,pathIndex=k,color=2})
if a.batchRouteNode then
a.batchRouteNode:addChild(q,1)
table.insert(e,q)
end
end
local r=MarchRouteCpt:new({pos1=f[k],pos2=f[k+1],isPoint=true,pathIndex=k,color=2})
if a.batchRouteNode then
a.batchRouteNode:addChild(r,2)
table.insert(e,r)
end
end
local s=MarchRouteCpt:new({pos1=f[#f],pos2=f[#f],isPoint=true,pathIndex=#f,color=2})
if a.batchRouteNode then
a.batchRouteNode:addChild(s,2)
table.insert(e,s)
a.goalEffect2:setVisible(true)
a.goalEffect2:setPosition(f[#f])
end
end
function ensureUidEntry(a,b)
if not a.activeRoutes[b]then
a.activeRoutes[b]={
curRoute={},
previewRoute={}
}
end
end
function getCurrentRoute(a,b)
if a.activeRoutes[b]then
return a.activeRoutes[b].curRoute
end
return nil
end
function getPreviewRoute(a,b,c)
if a.activeRoutes[b]then
if not c or a.activeRoutes[b].lastPreviewCoorCartId==c then
return a.activeRoutes[b].previewRoute and next(a.activeRoutes[b].previewRoute)
,a.activeRoutes[b].lastPreviewCoor,a.activeRoutes[b].lastPreviewCoorCartId
end
end
return nil
end
function getUserRoutes(a,b)return a.activeRoutes[b]or{}end
function getAllRoutes(a)return a.activeRoutes end
function removeCurrentRoute(a,b)
if not a.activeRoutes[b]then return end
local c=a.activeRoutes[b].curRoute
for d,e in pairs(c)do
e:removeFromParentAndCleanup(true)
end
a.goalEffect1:setVisible(false)
a.activeRoutes[b].curRoute={}
a:cleanupEmptyEntry(b)
end
function removeSameLastPreviewCoor(a,b,c,d)
if not a.activeRoutes[b]or not a.activeRoutes[b].lastPreviewCoor then return end
local e=g.tiledUtil:simplreCoorToKey(a.activeRoutes[b].lastPreviewCoor.coor)
print("DDDDDDDDDDDDDDD",d,c,e,a.activeRoutes[b].lastPreviewCoorCartId)
if not(d and d>0)and c==e or a.activeRoutes[b].lastPreviewCoorCartId==d then
print("DDDDDDDDDDDDDEEEEE")
a.activeRoutes[b].lastPreviewCoor=nil
a.activeRoutes[b].lastPreviewCoorCartId=nil
end
end
function removePreviewRoute(a,b,c)
if not a.activeRoutes[b]then return end
if c then
a.activeRoutes[b].lastPreviewCoor=nil
a.activeRoutes[b].lastPreviewCoorCartId=nil
end
a.goalEffect2:setVisible(false)
local d=a.activeRoutes[b].previewRoute
for e,f in pairs(d)do
f:removeFromParentAndCleanup(true)
end
a.activeRoutes[b].previewRoute={}
a:cleanupEmptyEntry(b)
end
function removeAllUserRoutes(a,b)
if not a.activeRoutes[b]then return end
a.activeRoutes[b].lastPreviewCoor=nil
a.activeRoutes[b].lastPreviewCoorCartId=nil
if a.activeRoutes[b].curRoute then
a:removeCurrentRoute(b)
end
if a.activeRoutes[b].previewRoute then
a:removePreviewRoute(b)
end
a.goalEffect1:setVisible(false)
a.goalEffect2:setVisible(false)
a.activeRoutes[b]=nil
end
function cleanupEmptyEntry(a,b)
if a.activeRoutes[b]then
if not a.activeRoutes[b].curRoute and not next(a.activeRoutes[b].curRoute)
and not a.activeRoutes[b].previewRoute and not next(a.activeRoutes[b].previewRoute)then
a.activeRoutes[b]=nil
end
end
end
function clearAllRoutes(a)
for b,c in pairs(a.activeRoutes)do
if c.curRoute and c.curRoute.dispose then
c.curRoute:dispose()
end
if c.previewRoute and c.previewRoute.dispose then
c.previewRoute:dispose()
end
end
a.activeRoutes={}
end
function onNewStep(a,b,c,d)
d=g.tiledUtil:simplreKeyToCoor(d)
if not g.mainData.superMapMapFodderData.userData.userSelfInfo or b~=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid then
return
end
for e,f in pairs(a.activeRoutes[b].curRoute)do
if f.pathIndex<c then
f:removeFromParentAndCleanup(true)
a.activeRoutes[b].curRoute[e]=nil
end
end
if not next(a.activeRoutes[b].curRoute)then
a.goalEffect1:setVisible(false)
end
if a.activeRoutes[b].lastPreviewCoor then
local h=MapCoorDto:new(d)
local i,j=a.proxy._mapIns:interfaceWithCoor(h,a.activeRoutes[b].lastPreviewCoor)
a:createPreviewRoute(b,j)
end
end
function regNote(a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,a.onCancelRoute,a)
end
function removeNote(a)removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,a)end
function onCancelRoute(a,b)
if not b or not b.data then
return
end
local c=b.data.Uid
a:removeCurrentRoute(c)
end
function dispose(a)
a:removeNote()
g.timerManager:removeTimer(a.timer)
a:clearAllRoutes()
if a.batchRouteNode then
if a.batchRouteNode:getParent()then
a.batchRouteNode:removeFromParentAndCleanup(true)
end
a.batchRouteNode=nil
a.goalEffect1:removeFromParentAndCleanup(true)
a.goalEffect2:removeFromParentAndCleanup(true)
end
a:removeResCache()
a.activeRoutes=nil
a.parent=nil
a.mapIns=nil
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/UserEntity",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
PathTargetBuilder=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetBuilder"
PathTargetHexStrategy=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetHexStrategy"
function createInstance(a)return CCSprite:createWithSpriteFrameName("fangxing_tong.png")end
function dispose(a)
a:stopMarchState()
if a.headIcon then
a.headIcon:removeFromParentAndCleanup(true)
a.headIcon=nil
end
a._targetBuilder=nil
a.marchData=nil
a._centerPath=nil
a._worldPath=nil
super.dispose(a)
end
function ctor(a,b)
super.ctor(a)
b=b or{}
if not b.mapIns then
print("Warning: UserEntity requires mapIns parameter")
return
end
a._proxy=SuperMapMapProxy:ins()
a.data={}
a.headFrame=nil
a.mapIns=b.mapIns
a.marchData=nil
a._running=false
a._targetBuilder=nil
end
function setData(a,b,c)
a.data=b.info or{}
a._marchColorManager=b.colorManager
a._marchRouteManager=b.routeManager
a.colorCpt=c
local d=a.data.BaseUserInfo or{}
local e=a.data.BaseUserWarInfo or{}
a.fodderConfig=g.databaseManager.clanContendFodderReader:getRowById(1)
a.marchData=e.BaseMarch
a:setHeadFrame()
a:setHeadIcon()
a:initMarchColor(true,ccp(0,0))
a:setEntityPosition()
end
function setHeadFrame(a)
local b=a.data.BaseUserInfo.GuildId
local c=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.GuildId or 0
local d=(b==c and b~=0)
local e
if d then
e="fangxing_tong.png"
else
e="fangxing_di.png"
end
local f=g.mainData.superMapMapFodderData.userData.userSelfInfo and g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
local h=a.data.BaseUserInfo.Uid
if h==f then
e="fangxing_wo.png"
end
local i=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(e)
if i then
a:setDisplayFrame(i)
end
end
function setHeadIcon(a)
local b=a.data.BaseUserInfo:getHeadIcon()or"pj_nanzhu"
b=b..".png"
local c=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(b)
if c then
if not a.headIcon then
a.headIcon=CCSprite:createWithSpriteFrame(c)
a.headIcon:setAnchorPoint(ccp(0.5,0.5))
a.headIcon:setPosition(ccp(a:getContentSize().width/2,a:getContentSize().height/2))
a:addChild(a.headIcon)
else
a.headIcon:setDisplayFrame(c)
end
else
if a.headIcon then
a.headIcon:setVisible(false)
end
end
local d=a.data.BaseUserInfo.Uid
local e=a.data.BaseUserInfo.GuildId
local f=g.mainData.superMapMapFodderData.userData.userSelfInfo and g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
local h=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.GuildId or 0
local i=(e==h and e~=0)
local j
if i then
if d==f then
if a.headIcon then a.headIcon:setPosition(ccp(33,43))end
else
if a.headIcon then a.headIcon:setPosition(ccp(23,30))end
end
else
if a.headIcon then a.headIcon:setPosition(ccp(23,30))end
end
end
function setEntityVisible(a,b)a:setVisible(b)if a.colorCpt then a.colorCpt:setVisible(b)end end
function setEntityPosition(a)
if not a.marchData or not a.mapIns then
return
end
local b=a._proxy:getUserCurrentBuildId(a.data)
if b then
local c=g.tiledUtil:simplreKeyToCoor(b)
local d=a.mapIns:getMap():convertCoorGToP(c,ccp(0,0),true)
if d then
a:setPosition(d)
if a._marchColorManager then a._marchColorManager:updateColorPosition(a.data.BaseUserInfo.Uid,d)end
end
end
end
function _getUsersData(a)
if g.mainData and g.mainData.superMapMapFodderData then
return g.mainData.superMapMapFodderData:getUserData()
end
return nil
end
function isMarching(a)
local b=a.data and a.data.BaseUserWarInfo
return b and b.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
end
_B(_M,"getMarchProgress",3224)
function startMarchState(a)a._running=true end
function stopMarchState(a)a._running=false end
function startMarchMove(a)
a:stopMarchState()
a:initMarchData()
a:updateMarchSpeed2()
a:startMarchState()
end
function getCurrentMarchRateSegment(a)
local b=g.timeManager:getServerTime()
local c=a.marchData:getMarchRateInfo()
for d,e in ipairs(c)do
local f=e.MarchRateStartTime or 0
local h=e.MarchRateEndTime or f
if b>=f and b<=h then
return e
end
end
return{MarchRate=a.defaultMarchRate}
end
_B(_M,"initMarchData",3034,"_ensureTargetBuilder",4487)
function _initMarchPathData(a)a.path=a.marchData.MarchPath end
function _initMarchTimingData(a)
a.defaultMarchRate=a.fodderConfig.walk
a.lastRateSegment={MarchRate=a.fodderConfig.walk}
a.lastRemainTime=a.fodderConfig.walk
local b=a.marchData:getCurrentIndexAndSegmentTime()
a.times=a.marchData:getMarchInfo()
a.curIndex=b.currentIndex
a.marchData.CurrentBuildId=a.path[a.curIndex]
a.segmentElapsedTime=b.segmentElapsedTime
local c=a.times and a.times[a.curIndex]or 0
a.remainTime=c-a.segmentElapsedTime
a._accTime=0
a.rateSegment=a:getCurrentMarchRateSegment()
a.curIndexRemainRateTime=a:getSegmentElapsedTime()
end
_B(_M,"getSegmentElapsedTime",5888,"_rebuildPath",7242)
function _addRoute(a)
local b=a.data.BaseUserInfo.Uid
local c=g.mainData.superMapMapFodderData.userData.userSelfInfo and g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
if b==c then
local d=a.data.BaseUserWarInfo.BaseMarch.TargetCartId
a._marchRouteManager:removeSameLastPreviewCoor(b,a.path[#a.path],d)
a._marchRouteManager:removePreviewRoute(b)
a._marchRouteManager:createCurrentRoute(b,a._centerPath,a.curIndex,d)
end
end
function changeMarchRate(a)
local b=a:getCurrentMarchRateSegment()
if b.MarchRate==a.rateSegment.MarchRate then
return
end
local c=a.rateSegment
local d=a.curSpeedX
local e=a.curSpeedY
a.rateSegment=a:getCurrentMarchRateSegment()
a.curSpeedX=a.curSpeedX*c.MarchRate/(a.rateSegment.MarchRate/1)
a.curSpeedY=a.curSpeedY*c.MarchRate/(a.rateSegment.MarchRate/1)
a:fixOffset(c,a.rateSegment,d,a.curSpeedX,e,a.curSpeedY)
end
_B(_M,"fixOffset",5493)
function updateMarchSpeed2(a)
if a._pathSize==0 or a.curIndex>=a._pathSize+1 then
return
end
local b=ccp(a:getPosition())
local c=a._worldPath[a.curIndex]
if a.curIndex==a._pathSize then
c=a._centerPath[a._pathSize]
end
if not c then
return
end
local d=c.x-b.x
local e=c.y-b.y
a.curSpeedX=d/(a.curIndexRemainRateTime)
a.curSpeedY=e/(a.curIndexRemainRateTime)
end
function update(a,b)
if not a._running then
return
end
if a.curIndex==a._pathSize+1 then
a._running=false
return
end
a:changeMarchRate()
if a._accTime<=a.times[a.curIndex]then
end
a:_updatePosition(b)
a._accTime=a._accTime+b
if not a._accTime or not a.times[a.curIndex]then
local c=1
return
end
local d=g.timeManager:getServerTime()
if not d or not a.marchData.MarchTimeArr[a.curIndex+1]then
local e=1
end
if d>=tonumber(a.marchData.MarchTimeArr[a.curIndex+1])then
a:_onMoveStepComplete()
end
end
_B(_M,"_updatePosition",5173)
function _onMoveStepComplete(a)
local b=ccp(a:getPosition())
a._accTime=0
a.curIndex=a.curIndex+1
if a.curIndex==a._pathSize+1 then
a._running=false
return
end
if a._marchColorManager then
a._marchColorManager:updateColorPosition(a.data.BaseUserInfo.Uid,a._centerPath[a.curIndex])
end
if a._marchRouteManager and a.path[a.curIndex]then
a._marchRouteManager:onNewStep(a.data.BaseUserInfo.Uid,a.curIndex,a.path[a.curIndex])
end
local c=a.rateSegment
if a.curIndex==a._pathSize then
c=a.lastRateSegment
end
a.curIndexRemainRateTime=c.MarchRate
a:updateMarchSpeed2()
if a._onMarchStep then
a:_onMarchStep(a.path[a.curIndex],a.curIndex)
end
if a.curIndex==a._pathSize then
if a._onMarchDone then
a:_onMarchDone()
end
end
end
function _onMarchStep(a,b,c)
local d=g.mainData.superMapMapFodderData.userData
if b then
if a.data and a.data.BaseUserWarInfo then
a.data.BaseUserWarInfo.BaseMarch.CurrentBuildId=b
local e=d.userSelfInfo.BaseUserInfo.Uid
if a.data.BaseUserInfo.Uid==e then
d.userSelfInfo.BaseUserWarInfo.BaseMarch:setCurrentBuildId(b)
end
end
end
local f=d:getSelfInfo()
sendNotification(g.superMapFodderConst.CC_PUSH_USER_COORID_CHANGE,{uid=a.data.BaseUserInfo.Uid})
if a.data.BaseUserInfo.Uid==f.BaseUserInfo.Uid then
sendNotification(g.superMapFodderConst.CC_NOTE_REFRESH_PREVIEW)
end
end
_B(_M,"_onMarchDone",2)
function initMarchColor(a,b,c)
if not a._marchColorManager then return end
if a.colorCpt then a.colorCpt:setVisible(b)return end
local d=g.mainData.superMapMapFodderData:getUserData()
local e=d.userSelfInfo and d.userSelfInfo.BaseUserInfo.Uid
local f=a.data.BaseUserInfo.Uid
if e~=f then
return
end
a.colorCpt=a._marchColorManager:createColor(f,{
position=c,
visible=b
})
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/UserEntityBatchManager",function(...) module(...,seeall("lib.Class"),_PS)
UserEntity=_RM"fodderBattle.mapView.mapComponent.route.UserEntity"
_B(_M,"ctor",6163,"addResCache",2540,"removeResCache",2542)
function initBatchNode(a)
if not a.parent then return end
a.batchNode=CCSpriteBatchNode:create("tiledMap/heroIcon/heroIcon.pvr.ccz",1000)
if a.batchNode then
local b=1
if a.mapIns and a.mapIns:getMap()then
b=a.mapIns:getMap():getTileMaxZOrder()+(g.superMapFodderConst and g.superMapFodderConst.ITEM_ZORDR_LV and g.superMapFodderConst.ITEM_ZORDR_LV.route_user or 20001)
end
a.batchNode:setZOrder(b)
a.parent:addChild(a.batchNode)
end
end
function initEntityPool(a)
for b=1,a.poolSize do
local c=UserEntity:new({mapIns=a.mapIns})
c:setVisible(false)
if a.batchNode then
a.batchNode:addChild(c)
end
table.insert(a.entityPool,c)
end
end
function getEntityFromPool(a,b)
local c=b.info
if#a.entityPool>0 then
local d=table.remove(a.entityPool,#a.entityPool)
if c then
d:setData(b)
end
return d
else
local e=UserEntity:new({mapIns=a.mapIns})
if c then
e:setData(b)
end
if a.batchNode then
a.batchNode:addChild(e)
end
return e
end
end
_B(_M,"returnEntityToPool",6220)
function addEntity(a,b)
local c=b.info
if not c then return nil end
local d=c.BaseUserInfo and c.BaseUserInfo.Uid
if not d then return nil end
if a.entities[d]then
a:removeEntity(d)
end
local e=a:getEntityFromPool(b)
if not e then return nil end
e:setData(b)
e:setVisible(true)
a.entities[d]=e
return e
end
_B(_M,"removeEntity",3857,"getEntity",758,"getAllEntities",80,"setEntitiesVisible",5522,"updateEntitiesPosition",5391,"updateEntityPosition",4142,"clearAllEntities",3065,"getPoolStatus",4552,"dispose",5366) end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/UserEntitySystem",function()return function(...) module(...,_SU"BaseUI",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
UserEntity=_RM"fodderBattle.mapView.mapComponent.route.UserEntity"
UserEntityBatchManager=_RM"fodderBattle.mapView.mapComponent.route.UserEntityBatchManager"
MarchRouteManager=_RM"fodderBattle.mapView.mapComponent.route.MarchRouteManager"
MarchMoveManager=_RM"fodderBattle.mapView.mapComponent.route.MarchMoveManager"
MarchColorManager=_RM"fodderBattle.mapView.mapComponent.route.MarchColorManager"
UserEntityVisionManager=_RM"fodderBattle.mapView.mapComponent.route.UserEntityVisionManager"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
local DEFAULT_VISION_RANGE=2
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_COORID_CHANGE,a._onCoorIdChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a._onCartCoorIdChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a._onMarchChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_STOP,a._onMarchStop,a)
regNotification(g.superMapFodderConst.CC_PUSH_MARCH_RATE_CHANGE,a._onMarchRateChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a._onUserPosChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_TILETOCART,a._onUserPosChangeForTileToCart,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_CARTTOTILE,a._onUserPosChangeForCartToTile,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,a._onMarchCancel,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a._onUserStateChange,a)
regNotification(g.noteConst.NOTE_BACKTO_GAME,a.onBackGame,a)
end
function _removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_COORID_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_COORID_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_STOP,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_STOP,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_MARCH_RATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_MARCH_RATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_TILETOCART,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_TILETOCART,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_CARTTOTILE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_CARTTOTILE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.NOTE_BACKTO_GAME,a)then
removeNotification(g.superMapFodderConst.NOTE_BACKTO_GAME,a)
end
end
function _onUserStateChange(a,b)
local c=b.data
if c.oldSt==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK and c.newSt==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD then
local d=a._entityBatchManager:getEntity(c.uid)
if not d then return end
d:setEntityVisible(false)
elseif c.oldSt==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH and c.newSt==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
local e=a:_getUsersData():getUserData(c.uid)
local f=a:_getUsersData().userSelfInfo and a:_getUsersData().userSelfInfo.BaseUserInfo.GuildId
if f==e.BaseUserInfo.GuildId then
a:addOurEntity(e)
else
a:addOtherEntity(e)
end
end
a:updateUserVision(b.data.uid)
end
function onBackGame(a,b)
local c=g.mainData.superMapMapFodderData:getUserData()
if not c then return end
local d=c:getAllUserListData()
for e,f in ipairs(d)do
local h=f.BaseUserInfo or{}
if f.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
local i=true
if a._visionManager then
i=a._visionManager:isInVision(f.BaseUserWarInfo.BaseMarch.CurrentBuildId)
end
a._marchMoveManager:startEntityMove(h.Uid,i)
else
local j=a._entityBatchManager:getEntity(h.Uid)
j:setEntityPosition()
end
end
a:startVisionTimer()
end
function _onMarchCancel(a,b)a:stopEntityMove(b.data.Uid)end
_B(_M,"_onUserPosChange",36)
function _onUserPosChangeForTileToCart(a,b)
local c=b.data
if c.uid then
local d=a:_getUsersData():getUserData(c.uid)
local e=d.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local f=a._entityBatchManager:getEntity(c.uid)
if not f then return end
f:setEntityVisible(false)
a._marchRouteManager:removeCurrentRoute(c.uid)
a:updateUserVision(c.uid)
end
end
function _onUserPosChangeForCartToTile(a,b)
local c=b.data
if c.uid then
local d=a:_getUsersData():getUserData(c.uid)
local e=d.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local f=a._entityBatchManager:getEntity(c.uid)
if not f then return end
f:setEntityPosition()
local h=true
if a._visionManager then
local i=g.mainData.superMapMapFodderData:getUserData()
local j=i:getUserData(c.uid)
a._visionManager:updateUserVision(c.uid)
h=a._visionManager:isInVision(j.BaseUserWarInfo.BaseMarch.CurrentBuildId)
end
f:setEntityVisible(h)
a:updateUserVision(c.uid)
end
end
function _onCoorIdChange(a,b)
local c=b.data or{}
if c.uid then
local d=a:_getUsersData()
local e=d.userSelfInfo and d.userSelfInfo.BaseUserInfo
if c.uid==e.uid then
end
a:updateUserVision(c.uid)
end
end
function _onCartCoorIdChange(a,b)
local c=b.data.cartId
local d=g.mainData.superMapMapFodderData.userData
local e=d:getSelfBaseUserWarInfo()
if e.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
end
if e.BaseMarch:isInCart()and c==e.BaseMarch.CurrentCartId then
local f=d:getSelfInfo()
local h,i,j=a._marchRouteManager:getPreviewRoute(f.BaseUserInfo.Uid)
if h then
local k,l=a._proxy:getPath(i,a.mapIns)
a._marchRouteManager:createPreviewRoute(f.BaseUserInfo.Uid,l)
end
end
end
function _onMarchStop(a,b)a:stopEntityMove(b.data.uid)end
function _onMarchChange(a,b)a:updateUserVision(b.data.uid)a:startEntityMove(b.data.uid)end
function _onMarchRateChange(a,b)a:changeEntityRate(b.data.uid)end
_B(_M,"ctor",3507)
function _initData(a,b)
b=b or{}
a.mapIns=b.mapIns
a._usersData=b.data or g.mainData.superMapMapFodderData:getUserData()
a._marchColorManager=MarchColorManager:new({
parent=a.mapIns:getMap(),
mapIns=a.mapIns
})
a._marchRouteManager=a.mapIns.marchRouteManager
a._marchRouteManager.userEntitySystem=a
a._entityBatchManager=UserEntityBatchManager:new({
parent=a,
mapIns=a.mapIns,
poolSize=50
})
a._marchMoveManager=MarchMoveManager:new({
entityBatchManager=a._entityBatchManager
})
a._visionManager=UserEntityVisionManager:ins({
visionRange=b.visionRange or DEFAULT_VISION_RANGE,
entityBatchManager=a._entityBatchManager,
mapIns=a.mapIns,
parent=a.mapIns:getMap()
})
a:initSystem()
end
_B(_M,"_updateAllEntities",4788)
function initSystem(a)
a:scheduleUpdateWithPriorityLua(function(b)
a:_updateAllEntities(b)
end,0)
a:createAllUserEntities()
a:startVisionTimer()
end
function setUsersData(a,b)a._usersData=b end
_B(_M,"_getUsersData",4072)
function createAllUserEntities(a)
local b=a:_getUsersData()
if not b then return end
local c=b:getSelfGuildUserList()
local d=b:getOtherGuildUserList()or{}
for e,f in ipairs(c)do
a:addOurEntity(f)
end
for g,h in ipairs(d)do
a:addOtherEntity(h)
end
end
function addEntity(a,b)
local c=a:_getUsersData().userSelfInfo and a:_getUsersData().userSelfInfo.BaseUserInfo.GuildId
if c==b.BaseUserInfo.GuildId then
a:addOurEntity(b)
else
a:addOtherEntity(b)
end
end
function addOurEntity(a,b)
local c=a:_getUsersData()
if not c then return end
local d=c.userSelfInfo and c.userSelfInfo.BaseUserInfo.GuildId
local e=c.userSelfInfo and c.userSelfInfo.BaseUserInfo.Uid
local f=b.BaseUserInfo or{}
local h=b.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
local i=b.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local j=f.Uid
if j and(h or i)then
local k=a._entityBatchManager:addEntity({
info=b,
colorManager=a._marchColorManager,
routeManager=a._marchRouteManager
})
if k then
local l=b.BaseUserWarInfo and b.BaseUserWarInfo.BaseMarch
if l:isInCart()then
k:setEntityVisible(false)
else
k:setEntityVisible(true)
end
if b.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
a._marchMoveManager:startEntityMove(j)
end
end
end
end
function addOtherEntity(a,b)
local c=a:_getUsersData()
if not c then return end
local d=b.BaseUserWarInfo and b.BaseUserWarInfo.BaseMarch
local e=d and d.CurrentBuildId
local f=d.CurrentCartId
local h=c.userSelfInfo and c.userSelfInfo.BaseUserInfo.GuildId
local i=b.BaseUserInfo or{}
local j=b.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
local k=b.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local l=i.Uid
if l and i.GuildId~=h and(j or k)then
local m=a._entityBatchManager:addEntity({
info=b,
colorManager=a._marchColorManager,
routeManager=a._marchRouteManager
})
if m then
local n=b.BaseUserWarInfo and b.BaseUserWarInfo.BaseMarch
local o=n and n.CurrentBuildId
local p=n.CurrentCartId
local q=a._visionManager:isInVision(o)
if n:isInCart()then
local r=g.mainData.superMapMapFodderData.fodderData:getFodderData(p)
o=r.BaseMarch.CurrentBuildId
end
if o then
local s=a:_coorIdToWorldPos(o)
if s then
if n:isInCart()then
m:setEntityVisible(false)
else
m:setEntityVisible(q and true or false)
end
end
end
if b.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
a._marchMoveManager:startEntityMove(l)
end
end
end
end
function startEntityMove(a,b)
local c=true
if a._visionManager then
local d=g.mainData.superMapMapFodderData:getUserData()
local e=d:getUserData(b)
c=a._visionManager:isInVision(e.BaseUserWarInfo.BaseMarch.CurrentBuildId)
end
return a._marchMoveManager:startEntityMove(b,c)
end
_B(_M,"changeEntityRate",1042,"stopEntityMove",1044,"isEntityMoving",1043)
function getVisionByCoor(a,b)return a._visionManager:getVisionByCoor(b)end
function refreshGuildVisions(a)return a._visionManager:refreshGuildVisions()end
function updateUserVision(a,b)
a._visionManager:updateUserVision(b)
sendNotification(g.superMapFodderConst.CC_NOTE_REFRESH_VISION)
end
function getVisions(a)return a._visionManager:getVisions()end
function startVisionTimer(a)a._visionManager:startVisionTimer()end
function _tickVision(a)a._visionManager:_tickVision()end
function stopVisionTimer(a)a._visionManager:stopVisionTimer()end
function _refreshEnemyVisibility(a,b)a._visionManager:_refreshEnemyVisibility(b)end
function _buildVisionSet(a)return a._visionManager:_buildVisionSet()end
function _hideUser(a,b)a._visionManager:_hideUser(b)end
_B(_M,"refreshFogOfWar",2,"_coorIdToWorldPos",7926)
function dispose(a)
a:stopVisionTimer()
a:_removeNoter()
if a._marchMoveManager then
a._marchMoveManager:stopAllMoves()
a._marchMoveManager=nil
end
if a._marchColorManager then
a._marchColorManager:dispose()
a._marchColorManager=nil
end
if a._visionManager then
a._visionManager:dispose()
a._visionManager=nil
end
if a._entityBatchManager then
a._entityBatchManager:dispose()
a._entityBatchManager=nil
end
super.dispose(a)
end end end,true)
_R("game/modules/fodderBattle/mapView/mapComponent/route/UserEntityVisionManager",function()return function(...) module(...,seeall("lib.Class"),_PS)
FogOfWarManager=_RM"fodderBattle.mapView.mapComponent.route.FogOfWarManager"
local DEFAULT_VISION_RANGE=2
_ins=nil
function ins(a,b)_ins=_ins or a:new(b)return _ins end
function getIns(a)if _ins then return _ins end end
function ctor(a,b)
super.ctor(a)
b=b or{}
a._visionRange=b.visionRange or DEFAULT_VISION_RANGE
a._entityBatchManager=b.entityBatchManager
a._marchMoveManager=b.marchMoveManager
a._mapIns=b.mapIns
a._visions={}
a._visionCoorIds={}
a._banVisionCoorIds={}
a._visibleSet={}
a._timerId=nil
a._fogOfWarManager=FogOfWarManager:new({
mapIns=a._mapIns,
parent=a._mapIns,
visionManager=a
})
end
_B(_M,"_getUsersData",4072)
function initGuildVisions(a)
local b=a:_getUsersData()
if not b then return a._visions end
local c=b:getSelfGuildUserList()or{}
a._visions={}
for d,e in ipairs(c)do
if e.BaseUserInfo and e.BaseUserInfo.Uid then
a:updateUserVision(e.BaseUserInfo.Uid)
end
end
end
function initUserVisionCoorIds(a)
a._visionCoorIds={}
for b,c in pairs(a._visions)do
for d,e in ipairs(c.coors)do
if not a._banVisionCoorIds[e.coorId]then
if a._visionCoorIds[e.coorId]then
a._visionCoorIds[e.coorId]=a._visionCoorIds[e.coorId]+1
else
a._visionCoorIds[e.coorId]=1
end
end
end
end
end
function initUserBanVisionCoorIds(a)
local b=g.mainData.superMapMapFodderData.guildsData
local c=b:getEnemyGuildInfo()
local d=c:getGuildHomeCoorArr()
for e,f in ipairs(d)do
local h=g.tiledUtil:simplreCoorToKey(f)
a._banVisionCoorIds[h]=true
end
end
function getMapRange(a,b,c)
local d=g.databaseManager.clanContendFodderReader:getRowById(1)
if b%2==1 then
return d.map_range_1
end
if b%2==0 then
return d.map_range_2
end
end
function getVisionByCoor(a,b)
local c
if type(b)=="table"then
c=b
else
c=g.tiledUtil:simplreKeyToCoor(b)
end
if not c then return{}end
local d=a:getMapRange(c.x)
local e={}
for f,h in ipairs(d)do
local i=ccp(c.x+h[1],c.y+h[2])
table.insert(e,{
coor=i,
coorId=g.tiledUtil:simplreCoorToKey(i),
})
end
return e
end
function updateUserVision(a,b)
if not b then return end
local c=a:_getUsersData()
if not c then return end
local d=c.userSelfInfo and c.userSelfInfo.BaseUserInfo.GuildId
local e=c:getUserData(b)
if not e then return end
if not(e.BaseUserInfo and e.BaseUserInfo.GuildId==d)then
return
end
local f=e.BaseUserWarInfo and e.BaseUserWarInfo.BaseMarch
local h=f and f.CurrentBuildId
if a._visions[b]then
for i,j in ipairs(a._visions[b].coors)do
if a._visionCoorIds[j.coorId]then
a._visionCoorIds[j.coorId]=a._visionCoorIds[j.coorId]-1
end
if a._visionCoorIds[j.coorId]and a._visionCoorIds[j.coorId]<=0 then
a._visionCoorIds[j.coorId]=nil
end
end
end
local k=e.BaseUserWarInfo.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
local l=e.BaseUserWarInfo.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
if k and l then
a._visions[b]=nil
return
end
if f:isInCart()then
a._visions[b]=nil
return
end
if h then
a._visions[b]={coors=a:getVisionByCoor(h)}
else
a._visions[b]=nil
end
if a._visions[b]then
for m,n in ipairs(a._visions[b].coors)do
if not a._banVisionCoorIds[n.coorId]then
if a._visionCoorIds[n.coorId]then
a._visionCoorIds[n.coorId]=a._visionCoorIds[n.coorId]+1
else
a._visionCoorIds[n.coorId]=1
end
end
end
end
end
function excludeSelfCoor(a,b,c)
local d={}
for e,f in ipairs(c)do
d[f]=true
end
local g={}
for h,i in ipairs(b)do
if not d[i]then
table.insert(g,i)
end
end
return g
end
function getCoorIdsFromVisionTb(a,b)
local c={}
if b then
for d,e in ipairs(b)do
if not a._banVisionCoorIds[e.coorId]then
table.insert(c,e.coorId)
end
end
end
return c
end
function getVisionByUid(a,b)a:updateUserVision(b)return a._visions[b]or{}end
function getVisionByCoorId(a,b)
local c=a:getVisionByCoor(b)
local d={}
for e,f in ipairs(c)do
if not a._banVisionCoorIds[f.coorId]then
if a._visionCoorIds[f.coorId]and a._visionCoorIds[f.coorId]>0 then
table.insert(d,f)
end
end
end
return d
end
function getVisions(a)return a._visions end
function _buildVisionSet(a)
local b={}
for c,d in pairs(a._visions)do
for e,f in ipairs(d.coors or{})do
if f.coorId then
b[f.coorId]=true
end
end
end
return b
end
function isInVision(a,b)
if a._banVisionCoorIds[b]then return false end
if not a._visionCoorIds[b]then return false end
return a._visionCoorIds[b]>0
end
function isInVisionUid(a,b,c)
local d={}
if not a._visions[b]then return false end
if a._banVisionCoorIds[c]then return false end
if a._visions[b]then
for e,f in ipairs(a._visions[b].coors)do
if f.coorId==c then return true end
end
end
return false
end
function startVisionTimer(a)
a:stopVisionTimer()
a:initGuildVisions()
a:initUserBanVisionCoorIds()
a._timerId=g.timerManager:addTimer(0.2,function()
a:_tickVision()
end,true)
end
_B(_M,"stopVisionTimer",2570)
function _tickVision(a)
a:refreshFogOfWar()
local b=a:_getUsersData()
if not b then return end
a:_refreshEnemyVisibility(b)
end
function refreshFogOfWar(a)
if a._fogOfWarManager then
a._fogOfWarManager:refreshByVisionSet()
end
end
function _showAndMoveUser(a,b)
local c=b.BaseUserInfo or{}
local d=c.Uid
if not d then return end
local e=a._entityBatchManager and a._entityBatchManager:getEntity(d)
if e then
e:setEntityVisible(true)
end
end
function _hideUser(a,b)
local c=a._entityBatchManager and a._entityBatchManager:getEntity(b)
if c then
c:setEntityVisible(false)
end
end
function _refreshEnemyVisibility(a,b)
local c=b:getOtherGuildUserList()or{}
for d,e in ipairs(c)do
local f=e.BaseUserInfo or{}
local h=f.Uid
local i=e.BaseUserWarInfo and e.BaseUserWarInfo.BaseMarch
local j=i and i.CurrentBuildId
local k=a:isInVision(j)
local l=e.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK or e.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
if k and l then
if not a._visibleSet[h]then
a:_showAndMoveUser(e)
end
a._visibleSet[h]=true
else
a:_hideUser(h)
a._visibleSet[h]=nil
end
sendNotification(g.superMapFodderConst.CC_NOTE_REFRESH_ENEMY_VISION,j)
end
end
function dispose(a)
a:stopVisionTimer()
a._visions={}
a._visionCoorIds={}
a._visibleSet={}
_ins=nil
if a._fogOfWarManager then
a._fogOfWarManager:dispose()
a._fogOfWarManager=nil
end
super.dispose(a)
end end end,true)
_R("game/modules/fodderBattle/mapView/mapData/SuperMapBattleData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapUtil=_RM"fodderBattle.mapView.mapUtil.SuperMapUtil"
MapObjectsFodderDto=_RU"tiledMap.mapDto.mapDtoAdapter.MapObjectsFodderDto"
TileObjectFodderDto=_RU"tiledMap.mapDto.mapDtoAdapter.TileObjectFodderDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
BuildInfoDto=_RM"fodderBattle.mapView.mapDto.BuildInfoDto"
DoBattleBeginArmyDto=_RM"fodderBattle.mapView.mapDto.fight.DoBattleBeginArmyDto"
UserBattleLogDto=_RM"fodderBattle.mapView.mapDto.fight.UserBattleLogDto"
SuperMapNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
_B(_M,"ctor",2296)
function toString(a)return"SuperMapBattleData"end
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN_FODDER,function(b)a:onPushDoBattleBegin(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_DOBATTLE_END_FODDER,function(b)a:onPushDoBattleEnd(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_DOBATTLE_END_FODDER)
end
function parseData(a,b)
a._allBattleList={}
for c,d in ipairs(b.battleInfo)do
local e=DoBattleBeginArmyDto:new(d)
table.insert(a._allBattleList,e)
end
end
function getBattleList(a)return a._allBattleList end
function getBattleListByCoorId(a,b,c)
local d={}
for e,f in ipairs(a._allBattleList)do
if f.BattleType==b and c and c==f.Id then
d[#d+1]=f
end
end
return d
end
function getBattleListByCoorIdRangeMap(a,b,c)
local d={}
for e,f in ipairs(c)do
for g,h in ipairs(a._allBattleList)do
if h.BattleType==b and f and f==h.Id then
d[#d+1]=h
end
end
end
return d
end
function checkUserIsFight(a,b)
for c,d in ipairs(a._allBattleList)do
if d.AtkUid==b or d.DefUid==b then
return true,d.BeginTime
end
end
return false
end
_B(_M,"getMapObjectsDto",92,"removeItemTableByCoor",2685)
function onPushDoBattleBegin(a,b)
local c=DoBattleBeginArmyDto:new(b.BattleBeginArmy)
table.insert(a._allBattleList,c)
sendNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,b.BattleBeginArmy)
end
function onPushDoBattleEnd(a,b)
local c=UserBattleLogDto:new(b)
for d,e in ipairs(a._allBattleList)do
if e.BattleType==b.BattleType and e.Id==b.Id then
table.remove(a._allBattleList,d)
end
end
sendNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,{dto=c})
end
_B(_M,"dispose",1003) end)
_R("game/modules/fodderBattle/mapView/mapData/SuperMapFoddersData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
FodderInfoDto=_RM"fodderBattle.mapView.mapDto.fodder.FodderInfoDto"
_B(_M,"ctor",2296)
function toString(a)return"SuperMapFodderData"end
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_NEW_OPEN_FODDER,function(b)a:onPushNewCart(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_MARCH_RATE_FODDER,function(b)a:onPushMarchRateChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_ARRIVE_FODDER,function(b)a:onPushCartArrive(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_BATTLE_SET_FODDER,function(b)a:onPushCarAccount(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_POS_CHANGE_FODDER,function(b)a:onPushCartPosChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_BATTLE_PATH_CHANGE_FODDER,function(b)a:onCarpathChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_BATTLE_BRANCH_CHANGE_FODDER,function(b)a:onPushBranchChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_CAR_OCCUPY_INFO,function(b)a:onPushCarOccupyInfo(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_OCCUPY_INFO)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_NEW_OPEN_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_MARCH_RATE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_ARRIVE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_BATTLE_SET_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_POS_CHANGE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_BATTLE_PATH_CHANGE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_CAR_BATTLE_BRANCH_CHANGE_FODDER)
end
function onPushCarOccupyInfo(a,b)
local c=a:getFodderData(b.CartId)
c.OccupyPos=b.OccupyPos
c.OccupySpeed=b.OccupySpeed
local d=g.mainData.legionCrossServerData:getGuildID()
if d==c.LeftGuildId then
c.OccupySpeed=-c.OccupySpeed
c.OccupyPos=-c.OccupyPos
end
end
function onCarpathChange(a,b)
a:onPushCartPosChange(b)
sendNotification(g.superMapFodderConst.CC_PUSH_CART_PATH_CHANGE,b)
end
function parseData(a,b)
a:initAllFodderData(b.FodderList)
a.carTotalTime={}
if a._schedulerId then
CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(a._schedulerId)
a._schedulerId=nil
end
a._schedulerId=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function(b)
a:_updateCarRobRate(b)
end,0,false)
end
function _updateCarRobRate(a,b)
for c,d in ipairs(a._allFodderList)do
local e=d.OccupySpeed
local f=g.databaseManager.clanContendFodderReader:getRowById(1)
local h=e*f.speed_parm*b
d.OccupyPos=d.OccupyPos+h
local i=f.range[1]
local j=f.range[1]+f.range[2]
if d.OccupyPos<-j then
d.OccupyPos=-j
end
if d.OccupyPos>j then
d.OccupyPos=j
end
local k=d.owner
d.owner=1
if d.OccupyPos<-i then
d.owner=2
elseif d.OccupyPos>=-i and d.OccupyPos<=i then
d.owner=3
end
if d.owner~=k then
sendNotification(g.superMapFodderConst.CC_PUSH_CART_OCCUPYINFO,ret)
end
end
end
function getMarchCarData(a)
local b={}
for c,d in ipairs(a._allFodderList)do
if d.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
table.insert(b,d)
end
end
return b
end
function initAllFodderData(a,b)
a._allFodderList={}
a._allFodderDict={}
for c,d in ipairs(b)do
local e=FodderInfoDto:new(d)
table.insert(a._allFodderList,e)
a._allFodderDict[d.CartId]=e
end
end
function inserFodderData(a,b)
local c=b.CartId
local d=a:getFodderData(c)
if not d then
d=FodderInfoDto:new(b)
table.insert(a._allFodderList,d)
a._allFodderDict[c]=d
else
d:updateData(b)
end
end
function removeFodderData(a,b)
for c,d in pairs(a._allFodderList)do
if(d==b)then
table.remove(b,c)
a._allFodderDict[b.CartId]=nil
return
end
end
end
function getFodderData(a,b)return a._allFodderDict[b]end
function getAllUserListData(a)return a._allFodderList end
function getAttackerAndDefanceQuene(a,b,c)
local d={}
local e={}
for f,h in ipairs(a._allUserList)do
local i=h.BaseUserWarInfo
local j=h.BaseUserInfo
local k=i.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local l=j.GuildId==c
local m=i.BaseMarch.CurrentBuildId==b
local n=i.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
local o=i.BaseMarch.TargetBuildId==b
if k and l and m then
table.insert(e,h)
elseif(n and o)and l then
table.insert(e,h)
end
if k and(not l)and m then
table.insert(d,h)
elseif(n and o)and(not l)then
table.insert(d,h)
end
end
return d,e
end
function getAttackerQuene(a,b,c)
local d={}
for e,f in ipairs(a._allUserList)do
local h=f.BaseUserWarInfo
local i=f.BaseUserInfo
local j=h.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local k=i.GuildId==c
local l=h.BaseMarch.CurrentBuildId==b
if j and l and(not k)then
table.insert(d,f)
end
end
return d
end
function getDefendQuene(a,b,c)
local d={}
for e,f in ipairs(a._allUserList)do
local h=f.BaseUserWarInfo
local i=f.BaseUserInfo
local j=h.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local k=i.GuildId==c
local l=h.BaseMarch.CurrentBuildId==b
if j and k and l then
table.insert(d,f)
end
end
return d
end
_B(_M,"isEmptyForDefendQuene",2796)
function isCartTile(a,b)
local c,d=false,nil
for e,f in ipairs(a._allFodderList)do
if f.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
if f.BaseMarch.CurrentBuildId==b then
d=f
c=true
break
end
end
end
return c,d
end
function getCartByPathId(a,b)
for c,d in ipairs(a._allFodderList)do
if d.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
if d.BaseMarch.PathId==b then
return d
end
end
end
end
function onPushChangePos(a,b)
local c=a:getFodderData(b.Uid)
c.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
end
function onPushStateChange(a,b)
local c=a:getFodderData(b.Uid)
local d=c.BaseUserWarInfo.State
local e=b.State
c.BaseUserWarInfo.State=b.State
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.State=b.State
end
if e==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD then
a.userSelfInfo.LastDeadTime=g.timeManager:getServerTime()
end
sendNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,{uid=b.Uid,oldSt=d,newSt=e})
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_STATE_CHANGE})
end
function onPushNewCart(a,b)
a:inserFodderData(b.NewCartInfo)
local c=a:getFodderData(b.NewCartInfo.CartId)
sendNotification(g.superMapFodderConst.CC_PUSH_NEW_CART,{fodderInfoDto=c})
end
function onPushCartPosChange(a,b)
local c=a:getFodderData(b.CartInfo.CartId)
c:updateData(b.CartInfo)
sendNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,{CartId=b.CartInfo.CartId,fodderInfoDto=c})
end
function onPushCartPathChange(a,b)
local c=a:getFodderData(b.CartInfo.CartId)
c:updateData(b.CartInfo)
sendNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,{CartId=b.CartId,fodderInfoDto=c})
end
function onPushBranchChange(a,b)
sendNotification(g.superMapFodderConst.CC_NOTE_BRANCH_CHANGE,b)
end
function onPushCarAccount(a,b)
local c=a:getFodderData(b.CartId)
c.CartState=b.CartState
if tonumber(b.FinalOwner)>0 then
g.mainData.superMapMapFodderData:setGuildWarScore(b.FinalOwner)
end
sendNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,b)
end
function onPushCartArrive(a,b)
local c=a:getFodderData(b.CartId)
c.CartState=b.CartState
sendNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,b)
end
function onPushMarchRateChange(a,b)
local c=a:getFodderData(b.CartId)
c.BaseMarch:updateMarchRate(b.MarchRateArr)
c.BaseMarch:updateMarchInfo(b.MarchTimeArr)
sendNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_RATE_CHANGE,b)
end
_B(_M,"dispose",1003) end)
_R("game/modules/fodderBattle/mapView/mapData/SuperMapGuildsData",function(...) module(...,seeall("lib.Class"),_PS)
BaseGuildInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseGuildInfoDto"
SuperMapUtil=_RM"fodderBattle.mapView.mapUtil.SuperMapUtil"
SuperMapNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
_B(_M,"ctor",1511,"toString",22,"regPush",2,"parseData",6447,"getAllGuildInfoDtos",83)
function getGuildInfoById(a,b)return a.guildInfoDtos[b]or{}end
_B(_M,"removeGuildInfoById",3623)
function getSelfGuildInfo(a)
local b=g.mainData.superMapMapFodderData.userData
local c=b.userSelfInfo.BaseUserInfo.GuildId
return a.guildInfoDtos[c]
end
function getEnemyGuildInfo(a)
local b=g.mainData.superMapMapFodderData.userData
local c=b.userSelfInfo.BaseUserInfo.GuildId
for d,e in pairs(a.guildInfoDtos)do
if e.GuildId~=c then
return e
end
end
end
function getTileColorByGuildId(a,b)
local c=g.mainData.superMapMapFodderData.userData
if b==c.userSelfInfo.BaseUserInfo.GuildId then
return"self"
end
for d,e in ipairs(a.guildIds)do
if e==b then
return d
end
end
end end)
_R("game/modules/fodderBattle/mapView/mapData/SuperMapItemsData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapUtil=_RM"fodderBattle.mapView.mapUtil.SuperMapUtil"
MapObjectsFodderDto=_RU"tiledMap.mapDto.mapDtoAdapter.MapObjectsFodderDto"
TileObjectFodderDto=_RU"tiledMap.mapDto.mapDtoAdapter.TileObjectFodderDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
BuildInfoDto=_RM"fodderBattle.mapView.mapDto.BuildInfoDto"
DoBattleBeginArmyDto=_RM"fodderBattle.mapView.mapDto.fight.DoBattleBeginArmyDto"
UserBattleLogDto=_RM"fodderBattle.mapView.mapDto.fight.UserBattleLogDto"
SuperMapNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
_B(_M,"ctor",2296,"toString",23,"regPush",2,"unRegPush",2)
function parseData(a,b)a.mapObjectsDto=MapObjectsFodderDto:new()end
_B(_M,"getMapObjectsDto",92,"removeItemTableByCoor",2685)
function onPushDoBattleBegin(a,b)
local c=a:getItemTableByBuildId(b.BuildId)
local d=DoBattleBeginArmyDto:new(b.BattleArmy)
c:insertDoBattle(d)
sendNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,b.BattleArmy)
end
function onPushDoBattleEnd(a,b)
local c=UserBattleLogDto:new(b)
local d=a:getItemTableByBuildId(b.BuildId)
d:removeDoBattle(b.BattleTime)
sendNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,{dto=c})
end
_B(_M,"dispose",1003) end)
_R("game/modules/fodderBattle/mapView/mapData/SuperMapMapData",function(...) module(...,_SC"BindableData",_PS)
SuperMapUsersData=_RM"fodderBattle.mapView.mapData.SuperMapUsersData"
SuperMapFoddersData=_RM"fodderBattle.mapView.mapData.SuperMapFoddersData"
SuperMapItemsData=_RM"fodderBattle.mapView.mapData.SuperMapItemsData"
SuperMapGuildsData=_RM"fodderBattle.mapView.mapData.SuperMapGuildsData"
SuperMapPropData=_RM"fodderBattle.mapView.mapData.SuperMapPropData"
SuperMapBattleData=_RM"fodderBattle.mapView.mapData.SuperMapBattleData"
BaseGuildInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseGuildInfoDto"
GiftDto=_RM"fodderBattle.mapView.mapDto.giftDto.GiftDto"
SuperMapNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
_B(_M,"ctor",1619,"toString",24,"getOpenSwitchEnums",688,"isFunctionOpen",8,"methodName",13,"methodArgs",2)
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ALLDATA_FODDER,function(b)a:onPushAllData(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ALLDATA_FODDER)
end
_B(_M,"setLoginRet",581)
function onPushAllData(a,b)
a:parseData(b,a.loginRet)
sendNotification(g.superMapFodderConst.CC_NOTI_PUSH_ALLDATA)
end
function getResponseData(a)
local b={
BattleField=1,
SelfUserInfo={
LastDeadTime=0,
Power=10000,
FreeReviveNum=4,
ReviveReduction=7,
UserWarInfo={
State=3,
Energy=120,
MarchData={
CurrentCoorId=24024,
TargetCoorId=23017,
CurrentCartId=0,
TargetCartId=0,
MarchStartTime=(g.timeManager:getServerTime()),
MarchEndTime=(g.timeManager:getServerTime()+2*9),
MarchRateArr={
{
MarchRate=2,
MarchRateStartTime=g.timeManager:getServerTime(),
MarchRateEndTime=(g.timeManager:getServerTime()+2*8),
}
},
MarchTimeArr={},
MarchPath={24023,23023,22023,22022,22021,22020,22019,22018,23017},
}
},
{
GuildId=g.mainData.legionCrossServerData:getGuildID(),
AvatarID=1,
}
},
UserList={
{
UserWarInfo={
State=3,
Energy=100,
MarchData={
CurrentCoorId=24023,
TargetCoorId=24023,
MarchStartTime=0,
MarchEndTime=0,
MarchRate=2,
MarchPath={},
}
},
UserInfo={
Points=10,
DeadNum=2,
LastDeadTime=3,
FreeReviveNum=4,
Power=10,
ReviveReduction=7,
UserId=1002,
UserName=lang("translate_4619"),
GuildId=20002,
Quality=2,
Uid=12349,
ServerId=2000098,
UtID=g.mainData.userdata.utid,
}
},
{
UserWarInfo={
State=3,
Energy=90,
MarchData={
CurrentCoorId=24023,
TargetCoorId=24023,
MarchStartTime=0,
MarchEndTime=0,
MarchRate=2,
MarchPath={},
}
},
UserInfo={
Points=10,
DeadNum=2,
LastDeadTime=3,
FreeReviveNum=4,
Power=1000,
ReviveReduction=7,
UserId=1003,
UserName=lang("translate_4620"),
Quality=2,
GuildId=20002,
Uid=12349445,
ServerId=2000098,
UtID=g.mainData.userdata.utid,
}
}
},
BattleList={
{
BattleType=2,
BeginTime=3,
Id=24023,
AtkUid=g.mainData.userdata.uid,
DefUid=12349,
},
{
BattleType=2,
BeginTime=3,
Id=24023,
AtkUid=12349445,
DefUid=12349,
},
},
ItemList={
{
ItemBaseInfo=
{
ItemId=1,
ItemTpl=1,
ItemState=2,
CoorId=24025,
Uid=g.mainData.userdata.uid,
UseNum=2,
UseTime=g.timeManager:getServerTime()-30,
},
PickInfo=
{
Uid=1203,
PickTime=129879979
}
},
{
ItemBaseInfo=
{
ItemId=2,
ItemTpl=4,
ItemState=2,
CoorId=4,
Uid=g.mainData.userdata.uid,
UseNum=2,
UseTime=g.timeManager:getServerTime()-30,
},
PickInfo=
{
Uid=1203,
PickTime=129879979
}
},
{
ItemBaseInfo=
{
ItemId=3,
ItemTpl=3,
ItemState=0,
CoorId=24025,
Uid=g.mainData.userdata.uid,
UseNum=2,
UseTime=g.timeManager:getServerTime()-30,
},
PickInfo=
{
Uid=1203,
PickTime=129879979
}
}
},
CartList={
{
CartId=10000,
MarchStartTime=(g.timeManager:getServerTime()),
MarchEndTime=(g.timeManager:getServerTime()+5*15),
CurrentCoorId=23017,
CartState=0,
CartBattleState=1,
MarchRateArr={
{
MarchRate=5,
MarchRateStartTime=g.timeManager:getServerTime(),
MarchRateEndTime=(g.timeManager:getServerTime()+70),
}
},
MarchTimeArr={},
PathId=1,
DoBattleQueue={
}
}
},
JoinGuildInfo={
{
GuildId=g.mainData.legionCrossServerData:getGuildID(),
GuildName=lang("translate_4621"),
TotalPower=22,
ServerId="11",
HomeCoorId=24024
},
{
GuildId=24100,
GuildName=lang("translate_4622"),
TotalPower=22,
ServerId="11",
HomeCoorId=26013
}
}
}
return b
end
function parseData(a,b,c)
local d=b
local e=b
if type(e)~="table"then return end
a.BattleField=e.BattleField
local f,h,i=e.SelfUserInfo,e.UserList,e.CartList
local j=e.JoinGuildInfo
local k=e.ItemList or{}
local l=e.BattleList or{}
a.guildWarInfo=e.GuildWarInfo or{}
a:_parseGuildWarInfoData(e.GuildWarInfo or{})
local m=(c and c.uid)or(g.mainData and g.mainData.userdata and g.mainData.userdata.uid)
a:_parseUserData(f,h,m)
a:_parseFodderData(i or{})
a:_parseBattleData(l)
a:_parseGuildInfo(j)
a:_parsePropListInfo(k)
a:_parseBuilderData()
end
function _parseGuildWarInfoData(a,b)
a.guildScoreData={}
for c,d in ipairs(b)do
a.guildScoreData[tostring(d.GuildId)]=d.Points
end
end
function gerGuildWarScore(a)return a.guildScoreData end
function setGuildWarScore(a,b)
local c=g.databaseManager.clanContendFodderReader:getRowById(1).cart_integral
a.guildScoreData[tostring(b)]=a.guildScoreData[tostring(b)]+c
end
function _parsePropListInfo(a,b)
if a.propData then
a.propData:dispose()
a.propData=nil
end
a.propData=SuperMapPropData:new({propList=b})
end
_B(_M,"_parseUserData",5086)
function _parseFodderData(a,b)
if a.fodderData then
a.fodderData:dispose()
a.fodderData=nil
end
a.fodderData=SuperMapFoddersData:new({FodderList=b})
end
function _parseBuilderData(a,b)
if not b then b={}end
if a.builderData then
a.builderData:dispose()
a.builderData=nil
end
a.builderData=SuperMapItemsData:new({buildInfo=b})
end
function _parseBattleData(a,b)
if not b then b={}end
if a.battleData then
a.battleData:dispose()
a.battleData=nil
end
a.battleData=SuperMapBattleData:new({battleInfo=b})
end
function getBattleData(a)return a.battleData end
_B(_M,"_parseGuildInfo",1833,"getItemsData",77,"getUserData",97)
function getFodderData(a)return a.fodderData end
function getSelfGuildUsers(a)
if not a.userData then return{}end
return a.userData:getSelfGuildUserList()
end
_B(_M,"dispose",1003) end)
_R("game/modules/fodderBattle/mapView/mapData/SuperMapPropData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
SuperMapPropDto=_RM"fodderBattle.mapView.mapDto.SuperMapPropDto"
function ctor(a,b)
super.ctor(a)
a:parseData(b.propList)
a:regPush()
if not a.timeId then
a.timeId=g.timerManager:addTimer(1,function()
a:initTimer()
end)
end
end
function toString(a)return"SuperMapPropData"end
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_ITEM_NEW_FODDER,function(b)a:onAddNewItem(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_ITEM_GET_FODDER,function(b)a:onPickSuccessItem(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_ITEM_DROP_FODDER,function(b)a:onDropSuccessItem(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_ITEM_USE_FODDER,function(b)a:onUseItem(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_ITEM_PICK_FODDER,function(b)a:dealPickInfo(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_ITEM_NEW_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_ITEM_GET_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_ITEM_DROP_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_ITEM_USE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_ITEM_PICK_FODDER)
end
function parseData(a,b)
g.util.dump(b,"propListpropList==========")
a._allPropList={}
a._allPropListDict={}
for c,d in ipairs(b)do
a:addPropDto(d)
end
end
function addPropDto(a,b)
local c=SuperMapPropDto:new(b)
table.insert(a._allPropList,c)
a._allPropListDict[b.ItemBaseInfo.ItemId]=c
end
function getNewItemId(a,b)
for c=#a._allPropList,1,-1 do
if a._allPropList[c].ItemBaseInfo.ItemState==1
and a._allPropList[c].ItemBaseInfo.Uid==b then
return a._allPropList[c].ItemBaseInfo.ItemTpl
end
end
end
function getItemByCoorID(a,b)
for c,d in ipairs(a._allPropList)do
if d.ItemBaseInfo.CoorId==b and d.ItemBaseInfo.ItemState==0 then
return d
end
end
end
function getAllPickableProp(a)
local b={}
for c,d in ipairs(a._allPropList)do
if d.ItemBaseInfo.ItemState==0 then
b[#b+1]=d
end
end
return b
end
function updateUseItemList(a,b)
for c,d in ipairs(a._allPropList)do
if d.ItemDb.item_type2==3
and d.ItemBaseInfo.ItemState==2 and d.ItemBaseInfo.Uid==b then
d.ItemBaseInfo.UseNum=d.ItemDb.item_effect_num
end
if d.ItemDb.item_type2==2
and d.ItemBaseInfo.ItemState==2 and d.ItemBaseInfo.Uid==b then
d.ItemBaseInfo.UseTime=g.timeManager:getServerTime()-d.ItemDb.item_time
end
if d.ItemDb.item_type2==4 and d.ItemBaseInfo.ItemState==2 and d.ItemBaseInfo.Uid==b then
d.ItemBaseInfo.UseNum=d.ItemDb.item_effect_num
end
end
end
function getUseItemList(a,b)
local c={}
local d={}
for e,f in ipairs(a._allPropList)do
if f.ItemDb.item_type2==3 and f.ItemBaseInfo.UseNum<f.ItemDb.item_effect_num and
f.ItemBaseInfo.ItemState==2 and f.ItemBaseInfo.Uid==b then
c[#c+1]=f
end
if f.ItemDb.item_type2==2 and f.ItemBaseInfo.UseTime+f.ItemDb.item_time>g.timeManager:getServerTime()
and f.ItemBaseInfo.ItemState==2 and f.ItemBaseInfo.Uid==b then
if not d[f.ItemBaseInfo.ItemTpl]then
d[f.ItemBaseInfo.ItemTpl]={}
end
table.insert(d[f.ItemBaseInfo.ItemTpl],f)
end
if f.ItemDb.item_type2==4 and f.ItemBaseInfo.UseNum<f.ItemDb.item_effect_num and
f.ItemBaseInfo.ItemState==2 and f.ItemBaseInfo.Uid==b then
c[#c+1]=f
end
end
for h,i in pairs(d)do
local j=0
local k=nil
for l,m in ipairs(i)do
_time=m.ItemBaseInfo.UseTime+m.ItemDb.item_time
if _time>j then
j=_time
k=m
end
end
c[#c+1]=k
end
return c
end
function onAddNewItem(a,b)
local c=a:getItemByCoorID(b.ItemBaseInfo.CoorId)
if c then
a:deleteNewItem(c.ItemBaseInfo.ItemId)
end
a:addPropDto(b)
sendNotification(g.superMapFodderConst.CC_PUSH_ITEM_APPEAR_EVENT,{oldItem=c,newItemInfo=b.ItemBaseInfo})
end
function onPickSuccessItem(a,b)
local c=b.ItemBaseInfo
a:onUpdateItem(c)
sendNotification(g.superMapFodderConst.CC_PUSH_ITEM_PICK_SUCCESS_EVENT,c)
end
function onDropSuccessItem(a,b)
local c=a:getItemByCoorID(b.ItemBaseInfo.CoorId)
if c then
a:deleteNewItem(c.ItemBaseInfo.ItemId)
a:addPropDto(b)
else
a:onUpdateItem(b.ItemBaseInfo)
end
sendNotification(g.superMapFodderConst.CC_PUSH_ITEM_DROP_SUCCESS_EVENT,{oldItem=c,newItemInfo=b.ItemBaseInfo})
end
function onUseItem(a,b)
local c=b.ItemBaseInfo
local d=a._allPropListDict[c.ItemId].ItemBaseInfo.UseTime
local e=g.databaseManager.superMapFodderBattleItemReader:getRowById(c.ItemTpl)
a:onUpdateItem(c)
if c.UseTime~=d then
sendNotification(g.superMapFodderConst.CC_PUSH_ITEM_USE_SHOW_EVENT,c)
end
sendNotification(g.superMapFodderConst.CC_PUSH_ITEM_USE_SUCCESS_EVENT,c)
end
function initTimer(a)
for b,c in ipairs(a._allPropList)do
if c.ItemDb.item_type2==2 and c.ItemBaseInfo.ItemState==2
and c.ItemBaseInfo.UseTime+c.ItemDb.item_time<=g.timeManager:getServerTime()then
a:deleteNewItem(c.ItemBaseInfo.ItemId)
if g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid==c.ItemBaseInfo.Uid then
sendNotification(g.superMapFodderConst.CC_NOTE_MESSAGE_ITEM_LIMIT,{c})
end
end
end
end
function onUpdateItem(a,b)
if b.ItemId then
for c,d in ipairs(a._allPropList)do
if d.ItemBaseInfo.ItemId==b.ItemId then
d:updateBaseInfo(b)
end
end
a._allPropListDict[b.ItemId]:updateBaseInfo(b)
end
end
function dealPickInfo(a,b)
local c=b
if c.ItemId then
for d,e in ipairs(a._allPropList)do
if e.ItemBaseInfo.ItemId==c.ItemId then
e:updatePickInfo(c)
end
end
a._allPropListDict[c.ItemId]:updatePickInfo(c)
sendNotification(g.superMapFodderConst.CC_PUSH_ITEM_START_PICK_EVENT,a._allPropListDict[c.ItemId])
end
end
function deleteNewItem(a,b)
if b then
for c,d in ipairs(a._allPropList)do
if d.ItemBaseInfo.ItemId==b then
table.remove(a._allPropList,c)
end
end
a._allPropListDict[b]=nil
end
end
function getPropData(a,b)return a._allPropListDict[b]end
function getAllPropListData(a)return a._allPropList end
_B(_M,"dispose",1003) end)
_R("game/modules/fodderBattle/mapView/mapData/SuperMapUsersData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
BaseUserInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseUserInfoDto"
BaseUserWarInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseUserWarInfoDto"
UserOtherInfoDto=_RM"fodderBattle.mapView.mapDto.base.UserOtherInfoDto"
UserSelfInfoDto=_RM"fodderBattle.mapView.mapDto.base.UserSelfInfoDto"
_B(_M,"ctor",2296,"toString",25)
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ENTER_MAP_FODDER,function(b)a:onPushEnterMap(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_CHANGE_POS_FODDER,function(b)a:onPushChangePos(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_STATE_CHANGE_FODDER,function(b)a:onPushStateChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_MARCH_FODDER,function(b)a:onPushMarch(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE_FODDER,function(b)a:onPushEnergyChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE_FODDER,function(b)a:onPushPointChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_POWER_CHANGE_FODDER,function(b)a:onPushPowerChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_BATTLE_RESULT_FODDER,function(b)a:onPushBattleResult(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_MARCH_RATE_CHANGE_FODDER,function(b)a:onPushMarchRateChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_MARCH_CANCEL_FODDER,function(b)a:onPushCancelMarch(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ENTER_MAP_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_CHANGE_POS_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_STATE_CHANGE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_MARCH_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_POWER_CHANGE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_BATTLE_RESULT_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_MARCH_RATE_CHANGE_FODDER)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_MARCH_CANCEL_FODDER)
end
_B(_M,"parseData",2768,"initAllUserData",6020,"inserUserData",5619,"removeUserData",3954,"getUserData",752,"getAllUserListData",40)
function getGuildUserList(a,b)
if not b then return{}end
local c={}
for d,e in ipairs(a._allUserList or{})do
if e.BaseUserInfo and e.BaseUserInfo.GuildId==b then
table.insert(c,e)
end
end
return c
end
function getSelfGuildUserList(a)
local b=a.userSelfInfo and a.userSelfInfo.BaseUserInfo and a.userSelfInfo.BaseUserInfo.GuildId
return a:getGuildUserList(b)
end
function getOtherGuildUserList(a)
local b=a.userSelfInfo and a.userSelfInfo.BaseUserInfo and a.userSelfInfo.BaseUserInfo.GuildId
local c={}
for d,e in ipairs(a._allUserList or{})do
if e.BaseUserInfo and e.BaseUserInfo.GuildId~=b then
table.insert(c,e)
end
end
return c
end
function initSelfUserData(a,b,c)
if type(b)~="table"then return end
local d={}
d.Uid=c or g.mainData.userdata.uid
d.RoleName=g.mainData.userdata.uname
d.ServerId=g.mainData.userdata.server_id
d.Power=b.Power
d.GuildId=g.mainData.legionCrossServerData:getGuildID()
d.DressID=g.mainData.userdata.dress_id
d.TitleID=g.mainData.playerTitleData:getMyTitle()
d.AvatarID=g.mainData.userdata.avatar_id or 0
d.Quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
d.UtID=g.mainData.userdata.utid
b.UserInfo=d
a.userSelfInfo=UserSelfInfoDto:new(b)
local e=b.UserWarInfo
local f={
UserWarInfo=e,
UserInfo=d
}
a:inserUserData(f)
end
_B(_M,"getSelfInfo",98,"getSelfBaseUserWarInfo",259)
function getCarAttackerAndDefanceQuene(a,b,c)
local d={}
local e={}
for f,h in ipairs(a._allUserList)do
local i=h.BaseUserWarInfo
local j=h.BaseUserInfo
local k=i.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local l=j.GuildId==c
local m=i.BaseMarch.CurrentCartId==b
local n=i.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
local o=i.BaseMarch.TargetCartId==b
if k and l and m then
table.insert(e,h)
elseif(n and o)and l then
table.insert(e,h)
end
if k and(not l)and m then
table.insert(d,h)
elseif(n and o)and(not l)then
table.insert(d,h)
end
end
return d,e
end
function getAttackerAndDefanceQuene(a,b,c)
local d={}
local e={}
for f,h in ipairs(a._allUserList)do
local i=h.BaseUserWarInfo
local j=h.BaseUserInfo
local k=i.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local l=j.GuildId==c
local m=i.BaseMarch.CurrentBuildId==b
local n=i.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
local o=i.BaseMarch.TargetBuildId==b
local p=i.BaseMarch.CurrentCartId==0
if k and l and m and p then
table.insert(e,h)
elseif(n and o)and l and p then
table.insert(e,h)
end
if k and(not l)and m and p then
table.insert(d,h)
elseif(n and o)and(not l)and p then
table.insert(d,h)
end
end
return d,e
end
function getRangeMapAttackerAndDefanceQueneByCoorIds(a,b,c)
local d={}
local e={}
local f=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
for h,i in ipairs(b)do
for j,k in ipairs(a._allUserList)do
local l=k.BaseUserWarInfo
local m=k.BaseUserInfo
local n=l.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local o=m.GuildId==c
local p=l.BaseMarch.CurrentBuildId==i
local q=l.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
local r=l.BaseMarch.TargetBuildId==i
local s=l.BaseMarch.CurrentCartId==0
local t=m.Uid~=f
if(n or q)and o and p and s and t then
table.insert(e,k)
elseif(q and r)and o and s then
end
if(n or q)and(not o)and p and s and t then
table.insert(d,k)
elseif(q and r)and(not o)and s and t then
end
end
end
return d,e
end
function getAttackerQuene(a,b,c)
local d={}
for e,f in ipairs(a._allUserList)do
local h=f.BaseUserWarInfo
local i=f.BaseUserInfo
local j=h.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local k=i.GuildId==c
local l=h.BaseMarch.CurrentBuildId==b
local m=h.BaseMarch.CurrentCartId==0
if j and l and(not k)and m then
table.insert(d,f)
end
end
return d
end
function getDefendQuene(a,b,c)
local d={}
for e,f in ipairs(a._allUserList)do
local h=f.BaseUserWarInfo
local i=f.BaseUserInfo
local j=h.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local k=i.GuildId==c
local l=h.BaseMarch.CurrentBuildId==b
local m=h.BaseMarch.CurrentCartId==0
if j and k and l and m then
table.insert(d,f)
end
end
return d
end
function getCarListByID(a,b)
local c,d={},{}
for e,f in ipairs(a._allUserList)do
local h=f.BaseUserWarInfo
local i=f.BaseUserInfo
local j=h.BaseMarch
local k=h.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
local l=i.GuildId==g.mainData.legionCrossServerData:getGuildID()
local m=true
local n=j.CurrentCartId~=0 and j.CurrentCartId==b
if k and m and(not l)and n then
table.insert(d,{id=j.CurrentCartId})
end
if k and m and l and n then
table.insert(c,{id=j.CurrentCartId})
end
end
return c,d
end
_B(_M,"isEmptyForDefendQuene",2796)
function getMarchUsersData(a)
local b={}
for c,d in pairs(a._allUserDict)do
if d.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
b[c]=d
end
end
return b
end
function onPushEnterMap(a,b)
a:inserUserData(b)
sendNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,b.UserInfo.Uid)
end
function onPushChangePos(a,b)
local c=a:getUserData(b.Uid)
local d=0
if c.BaseUserWarInfo.BaseMarch.CurrentCartId~=0 and b.CurrentCartId==0 then
d=1
end
if c.BaseUserWarInfo.BaseMarch.CurrentCartId==0 and b.CurrentCartId~=0 then
d=2
end
c.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentCoorId
c.BaseUserWarInfo.BaseMarch.CurrentCartId=b.CurrentCartId
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentCoorId
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentCartId=b.CurrentCartId
end
if d==1 then
sendNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_CARTTOTILE,{uid=b.Uid})
elseif d==2 then
sendNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE_FOR_TILETOCART,{uid=b.Uid})
end
sendNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,{uid=b.Uid})
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_CHANGE_POS})
end
function onPushStateChange(a,b)
local c=a:getUserData(b.Uid)
local d=c.BaseUserWarInfo.State
local e=b.State
c.BaseUserWarInfo.State=b.State
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.State=b.State
end
if e==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD then
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.LastDeadTime=g.timeManager:getServerTime()
g.mainData.superMapMapFodderData.propData:updateUseItemList(b.Uid)
end
end
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH and e==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
local f=g.mainData.superMapMapFodderData.guildsData:getGuildInfoById(c.BaseUserInfo.GuildId)
local h=f:getGuildCenterCoorId()
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId=h
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentCartId=0
a.userSelfInfo.BaseUserWarInfo.BaseMarch.TargetCartId=0
end
c.BaseUserWarInfo.BaseMarch.CurrentBuildId=h
c.BaseUserWarInfo.BaseMarch.CurrentCartId=0
c.BaseUserWarInfo.BaseMarch.TargetCartId=0
end
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD
and e==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH
and b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
sendNotification(g.superMapFodderConst.CC_PUSH_USER_REVIVE_CHANGE)
end
sendNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,{uid=b.Uid,oldSt=d,newSt=e})
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_STATE_CHANGE_FODDER})
end
function onPushRevive(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.DeadNum=b.DeadNum
a.userSelfInfo.FreeReviveNum=b.FreeReviveNum
sendNotification(g.superMapFodderConst.CC_PUSH_USER_REVIVE_CHANGE)
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_REVIVE})
end
end
function onPushMarch(a,b)
if b.MarchData.MarchStartTime==b.MarchData.MarchEndTime then
sendNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_STOP,{uid=b.Uid})
return
end
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo:updateMarchDto(b.MarchData)
local d=c.BaseUserWarInfo.State
local e=c.BaseUserInfo.GuildId
local f=c.BaseUserWarInfo.BaseMarch
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo:updateMarchDto(b.MarchData)
end
sendNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,{uid=b.Uid,marchDto=f,guildId=e,oldSt=d})
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_MARCH_FODDER,uid=b.Uid,marchDto=f})
end
function onPushCancelMarch(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.BaseMarch:setCurrentBuildId(b.CurrentCoorId)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch:setCurrentBuildId(b.CurrentCoorId)
end
sendNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,b)
end
function onPushEnergyChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.Energy=b.Energy
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.Energy=b.Energy
end
sendNotification(g.superMapFodderConst.CC_PUSH_USER_ENERGY_CHANGE)
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_ENERGY_CHANGE})
end
function onPushPointChange(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.Points=b.Points
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POINTS_CHANGE})
end
end
function onPushPowerChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserInfo.Power=tonumber(b.Power)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserInfo.Power=tonumber(b.Power)
end
sendNotification(g.superMapFodderConst.CC_PUSH_USER_POWER_CHANGE)
sendNotification(g.superMapFodderConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POWER_CHANGE})
end
function onPushBattleResult(a,b)
a.BattleResult=b
sendNotification(g.superMapFodderConst.CC_PUSH_BATTLE_RESULT,b)
end
function onPushMarchRateChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.BaseMarch:updateMarchRate(b.MarchRateArr)
c.BaseUserWarInfo.BaseMarch:updateMarchInfo(b.MarchTimeArr)
local d=c.BaseUserWarInfo.BaseMarch
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch:updateMarchRate(b.MarchRateArr)
a.userSelfInfo.BaseUserWarInfo.BaseMarch:updateMarchInfo(b.MarchTimeArr)
end
sendNotification(g.superMapFodderConst.CC_PUSH_MARCH_RATE_CHANGE,{uid=b.Uid,marchDto=d})
end
function getAliveNum(a)
local b=0
local c=a.userSelfInfo.BaseUserInfo.GuildId
for d,e in pairs(a._allUserDict)do
if e.BaseUserWarInfo.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD
and e.BaseUserWarInfo.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH
and e.BaseUserInfo.GuildId==c then
b=b+1
end
end
return b
end
_B(_M,"dispose",1003) end)
_R("game/modules/fodderBattle/mapView/mapDto/BuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
DoBattleBeginArmyDto=_RM"fodderBattle.mapView.mapDto.fight.DoBattleBeginArmyDto"
_B(_M,"ctor",1510,"getClassType",18)
function initData(a,b)
a.data=b
a.BuildId=b.BuildId
a.GuildId=b.GuildId
a.BuildTId=b.BuildTId
a.InitGuildId=b.InitGuildId
a.coorId=b.TiledPos
a.coor=a.coor or g.tiledUtil:simplreKeyToCoor(b.TiledPos)
a.DoBattleQueue={}
if b.DoBattleQueue then
for c,d in ipairs(b.DoBattleQueue)do
local e=DoBattleBeginArmyDto:new(d)
table.insert(a.DoBattleQueue,e)
end
end
end
_B(_M,"insertDoBattle",1257,"getDoBattleIndex",3103,"removeDoBattle",2680,"getDoBattle",750,"getBuildFightQuene",39,"isBuildFighting",1224,"checkUserIsFight",4399)
function isHomeBuild(a)
local b=g.databaseManager.superMapFodderBuilderReader:getRowById(a.BuildTId)
if b.build_type==g.superMapFodderConst.CC_ITEM_TYPE.base_camp then
return true
end
return false
end
_B(_M,"isOccupied",249)
function getDb(a)
a.buildDb=a.buildDb or g.databaseManager.superMapFodderBuilderReader:getRowById(a.BuildTId)
return a.buildDb
end
function getCityDb(a)
a.cityDb=a.cityDb or g.databaseManager.superMapFodderCityReader:getRowById(a.BuildId)
return a.cityDb
end
_B(_M,"isSelfBuild",2,"dispose",2933) end)
_R("game/modules/fodderBattle/mapView/mapDto/SuperMapPropDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"SuperMapPropDto"end
function initData(a,b)
a.data=b
a.ItemBaseInfo={}
a.PickInfo={}
a:updateBaseInfo(b.ItemBaseInfo or{})
a:updatePickInfo(b.PickInfo or{})
a:getDb()
end
function updatePickInfo(a,b)a.PickInfo.Uid=b.Uid a.PickInfo.PickTime=b.PickTime end
function updateBaseInfo(a,b)
a.ItemBaseInfo.ItemId=b.ItemId
a.ItemBaseInfo.ItemTpl=b.ItemTpl
a.ItemBaseInfo.ItemState=b.ItemState
a.ItemBaseInfo.CoorId=b.CoorId
a.ItemBaseInfo.Uid=b.Uid
a.ItemBaseInfo.UseNum=b.UseNum
a.ItemBaseInfo.CreateTime=b.CreateTime
a.ItemBaseInfo.UseTime=b.UseTime
end
function getDb(a)
a.ItemDb=a.ItemDb or g.databaseManager.superMapFodderBattleItemReader:getRowById(a.ItemBaseInfo.ItemTpl)
return a.ItemDb
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/SuperMapRankItemDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",2)
function parseData(a,b,c,d,e)
a.index=c
a.rank=d
a.uid=b.uid
a.pid=b.pid
a.uname=b.uname
a.plat=b.plat
a.quality=tonumber(b.quality or 1)
a.vip=b.vip
a.dress_id=b.dress_id
a.avatar_id=b.avatar_id or 0
a.title_id=b.title_id or 0
a.htid=b.htid
a.utid=b.utid
a.level=b.level
a.fight_force_max=b.fight_force
a.fighting=b.fight_force
a.server_id=b.server_id
a.cg_uid=b.cg_uid
a.points=b.points
a.cross_guild_id=b.cross_guild_id
a.guild_name=b.guild_name
a.guild_level=b.guild_level
a.fight_force=b.fight_force
a.grain_num=b.grain_num
a.guild_icon=b.guild_icon
a.guild_sid=b.guild_sid
a.tabIndex=e
end end)
_R("game/modules/fodderBattle/mapView/mapDto/base/BaseGuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",14,"initData",709)
function updateData(a,b)
a.GuildId=b.GuildId
a.GuildName=b.GuildName
a.ServerId=tonumber(b.ServerId)
a.HomeCoorId=b.HomeCoorId
a.HomeCoor=g.tiledUtil:simplreKeyToCoor(a.HomeCoorId)
a.buildId=nil
a.HomeCoorArr={}
a:initGuildHomeCoorArr()
end
function isHomeCenter(a,b)
for c,d in ipairs(b)do
if d[1]==a.HomeCoor.x and d[2]==a.HomeCoor.y then
return true
end
end
return false
end
function initCoorArr(a,b)
a.HomeCoorArr={}
if type(b)=="table"then
for c,d in ipairs(b)do
table.insert(a.HomeCoorArr,ccp(d[1],d[2]))
end
end
end
function initGuildHomeCoorArr(a)
local b=g.databaseManager.clanContendFodderReader:getRowById(1)
local c=b.center1
local d=b.center2
local e=a.HomeCoor
if a:isHomeCenter(c)then
a:initCoorArr(c)
a.buildId=1005
elseif a:isHomeCenter(d)then
a:initCoorArr(d)
a.buildId=1006
end
end
function getGuildHomeCoorArr(a)
if next(a.HomeCoorArr)==nil then
a:initGuildHomeCoorArr()
end
return a.HomeCoorArr
end
function isInCoorArrByCoor(a,b,c)
for d,e in ipairs(b)do
if e.x==c.x and e.y==c.y then
return true
end
end
return false
end
function isInSelfGuildCoorArr(a,b)return a:isInCoorArrByCoor(a.HomeCoorArr,b)end
function getGuildCenterCoorId(a)return a.HomeCoorId end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/base/BaseMarchDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseMarchRateDto=_RM"fodderBattle.mapView.mapDto.base.BaseMarchRateDto"
_B(_M,"ctor",1510,"getClassType",15,"initData",709)
function updateData(a,b)
a.CurrentBuildId=b.CurrentCoorId
a.TargetBuildId=b.TargetCoorId
a.CurrentCartId=b.CurrentCartId
a.TargetCartId=b.TargetCartId
a.MarchStartTime=tonumber(b.MarchStartTime)
a.MarchEndTime=tonumber(b.MarchEndTime)
a.MarchPath=b.MarchPath or{}
a:updateMarchRate(b.MarchRateArr)
a:updateMarchInfo(b.MarchTimeArr)
end
_B(_M,"setCurrentBuildId",546)
function updateMarchRate(a,b)
b=b or{}
a.MarchRateData={}
for c,d in ipairs(b or{})do
local e={
MarchRate=d.MarchRate,
MarchRateStartTime=d.MarchRateStartTime,
MarchRateEndTime=d.MarchRateEndTime
}
local f=BaseMarchRateDto:new(e)
table.insert(a.MarchRateData,f)
end
end
function updateMarchInfo(a,b)
b=b or{}
a.ServerMarchTimeArr=b
a.MarchTimeArr={}
for c,d in ipairs(b)do
table.insert(a.MarchTimeArr,tonumber(d))
end
if not next(b)then return end
a.marchTimes={}
for e=2,#b do
local f=tonumber(b[e])-tonumber(b[e-1])
table.insert(a.marchTimes,f)
end
local h=g.databaseManager.clanContendFodderReader:getRowById(1)
a.MarchTimeArr[#a.MarchTimeArr+1]=a.MarchTimeArr[#a.MarchTimeArr]+h.walk
a.marchTimes[#a.marchTimes+1]=h.walk
end
_B(_M,"getCurrentIndexAndSegmentTime",7841)
function getMarchInfo(a)return a.marchTimes end
function getMarchRateInfo(a)return a.MarchRateData end
_B(_M,"getCurCoorId",2976)
function isInCart(a)return a.CurrentCartId~=0 end
_B(_M,"getMarchCurrentBuildId",2971,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/base/BaseMarchRateDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"BaseMarchRateDto"end
_B(_M,"initData",709)
function updateData(a,b)
if not b then return end
a.MarchRate=tonumber(b.MarchRate)or 0
a.MarchRateStartTime=tonumber(b.MarchRateStartTime)or 0
a.MarchRateEndTime=tonumber(b.MarchRateEndTime)or 0
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/base/BaseUserInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",16,"initData",709,"updateData",6881)
function getHeadIcon(a,b,c,d)
local e=a.UtID
local f=a.Quality
local h=a.DressID
h=h or 1
local i=g.databaseManager.fashionReader:getRowById(h)
f=g.databaseManager.heroReader:getRowById(e).init_quality
local j=g.databaseManager.currentConfigReader:getHeroTypeByUtid(e)
local k=i["head_pic"][j]
k=string.gsub(k,".*/","")
return k
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/base/BaseUserWarInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseMarchDto=_RM"fodderBattle.mapView.mapDto.base.BaseMarchDto"
_B(_M,"ctor",1510,"getClassType",17,"initData",709,"updateData",2979,"updateMarchDto",3398)
function updateMarchRate(a,b)
if a.BaseMarch then
a.BaseMarch:updateMarchRate(b)
end
end
function isTouchEnable(a)
local b,c,d
b=a.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH
c=a.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD
d=a.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER
if not b then
return false,lang("translate_4623")
end
if not c then
return false,lang("translate_3667")
end
if not d then
return false,lang("translate_3668")
end
return true
end
function isGameOver(a)
if a.State==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
return true
end
end
_B(_M,"dispose",2932) end)
_R("game/modules/fodderBattle/mapView/mapDto/base/UserOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",30,"initData",709,"updateData",5461,"dispose",4759) end)
_R("game/modules/fodderBattle/mapView/mapDto/base/UserSelfInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"fodderBattle.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",31,"initData",709)
function updateData(a,b)
a.ReviveReduction=b.ReviveReduction or 0
a.Points=b.Points
a.DeadNum=b.DeadNum
a.LastDeadTime=b.LastDeadTime
a.FreeReviveNum=b.FreeReviveNum
a.UnUseItemId=b.UnUseItemId
a.BaseUserWarInfo=a.BaseUserWarInfo or BaseUserWarInfoDto:new(b.UserWarInfo)
a.BaseUserInfo=a.BaseUserInfo or BaseUserInfoDto:new(b.UserInfo)
a.BaseUserWarInfo:updateData(b.UserWarInfo)
a.BaseUserInfo:updateData(b.UserInfo)
end
function setUseItemId(a,b)a.UnUseItemId=b end
function getUseItemId(a)return a.UnUseItemId end
_B(_M,"dispose",4759) end)
_R("game/modules/fodderBattle/mapView/mapDto/fight/DoBattleBeginArmyDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"DoBattleBeginArmyDto"end
_B(_M,"initData",709)
function updateData(a,b)
a.BeginTime=b.BeginTime
a.AtkUid=b.AtkUid
a.DefUid=b.DefUid
a.BattleType=b.BattleType
a.Id=b.Id
end
function isPvE(a)return a.DefUid==0 end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/fight/UserBattleLogDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"UserBattleLogDto"end
function initData(a,b)
a.data=b
a.AtkUid=b.AtkUid
a.DefUid=b.DefUid
a.BuildId=b.BuildId
a.IsAtkWin=b.IsAtkWin
a.ReportId=b.ReportId
a.BattleTime=b.BattleTime
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/fodder/FodderInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
FodderMarchDto=_RM"fodderBattle.mapView.mapDto.fodder.FodderMarchDto"
_B(_M,"ctor",1510)
function getClassType(a)return"FodderInfoDto"end
_B(_M,"initData",709)
function updateData(a,b)
a.CartId=b.CartId
a.CartState=b.CartState
local c={
CartId=b.CartId,
CurrentCoorId=b.CurrentCoorId,
MarchStartTime=b.MarchStartTime,
MarchEndTime=b.MarchEndTime,
MarchRateArr=b.MarchRateArr,
MarchTimeArr=b.MarchTimeArr,
PathId=b.PathId
}
a:updateMarchDto(c)
a:updateOccupyInfo(b.OccupyInfo or{})
end
function updateOccupyInfo(a,b)
a.OccupyPos=b.OccupyPos or 0
a.OccupySpeed=b.OccupySpeed or 0
a.LeftGuildId=b.LeftGuildId
a.RightGuildId=b.RightGuildId
local c=g.mainData.legionCrossServerData:getGuildID()
if c==a.LeftGuildId then
a.OccupySpeed=-a.OccupySpeed
a.OccupyPos=-a.OccupyPos
end
end
function updateMarchDto(a,b)
if a.BaseMarch then
a.BaseMarch:updateData(b)
else
a.BaseMarch=FodderMarchDto:new(b)
end
end
function getFodderBattleState(a)
local b=g.mainData.superMapMapFodderData.battleData:getBattleListByCoorId(0,a.CartId)
return#b>0
end
function getFodderAniState(a)
if a.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_SETTLE then
a.aniState=g.superMapFodderConst.FODDER_ANI_STATE.DEAD
return a.aniState
end
local b=a:getFodderBattleState()
if b then
a.aniState=g.superMapFodderConst.FODDER_ANI_STATE.BATTLE
else
a.aniState=g.superMapFodderConst.FODDER_ANI_STATE.MARCH
end
return a.aniState
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/fodder/FodderMarchDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseMarchRateDto=_RM"fodderBattle.mapView.mapDto.base.BaseMarchRateDto"
_B(_M,"ctor",1510)
function getClassType(a)return"FodderMarchDto"end
_B(_M,"initData",709)
function updateData(a,b)
a.PathId=b.PathId
a.fodderDb=g.databaseManager.superMapFodderRoadPathReader:getRowById(a.PathId)
a.CartId=b.CartId
a.CurrentBuildId=b.CurrentCoorId
a.MarchStartTime=tonumber(b.MarchStartTime)
a.MarchEndTime=tonumber(b.MarchEndTime)
a:initPath()
a.MarchTimeArr=b.MarchTimeArr
a:updateMarchRate(b.MarchRateArr)
a:updateMarchInfo(b.MarchTimeArr)
end
function initPath(a)
a.MarchPathDb={}
a.MarchPath={}
local b=false
local c=a.fodderDb.tiled_cell
for d,e in ipairs(c)do
local f=ccp(e[1],e[2])
local h=g.tiledUtil:simplreCoorToKey(f)
table.insert(a.MarchPathDb,h)
if h==a.CurrentBuildId then
b=true
end
if b then
table.insert(a.MarchPath,h)
end
end
a.TargetBuildId=a.MarchPath[#a.MarchPath]
end
function isPass(a)
local b=a.fodderDb.switchXY
local c=g.tiledUtil:simplreCoorToKey({x=b[1],y=b[2]})
local d,e=1,1
for f,h in ipairs(a.MarchPath)do
if h==a.CurrentBuildId then
d=f
end
if h==c then
e=f
end
end
return d>=e
end
function getFodderName(a)return a.fodderDb.path_name..a.CartId end
function getDistanceNum(a)
local b=1
for c,d in ipairs(a.MarchPath)do
if d==a.CurrentBuildId then
b=c
end
end
return#a.MarchPath-b
end
function updateMarchRate(a,b)
b=b or{}
a.MarchRateData={}
for c,d in ipairs(b)do
local e={
MarchRate=d.MarchRate,
MarchRateStartTime=d.MarchRateStartTime,
MarchRateEndTime=d.MarchRateEndTime
}
local f=BaseMarchRateDto:new(e)
table.insert(a.MarchRateData,f)
end
end
function updateMarchInfo(a,b)
b=b or{}
a.ServerMarchTimeArr=b
a.MarchTimeArr={}
for c,d in ipairs(b)do
table.insert(a.MarchTimeArr,tonumber(d))
end
if not next(b)then return end
a.marchTimes={}
for e=2,#b do
local f=tonumber(b[e])-tonumber(b[e-1])
table.insert(a.marchTimes,f)
end
end
_B(_M,"getCurrentIndexAndSegmentTime",7841)
function getMarchInfo(a)return a.marchTimes end
function getMarchRateInfo(a)return a.MarchRateData end
_B(_M,"getCurCoorId",2976,"getMarchCurrentBuildId",2971,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapDto/giftDto/GiftDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"GiftDto"end
_B(_M,"initData",709)
function updateData(a,b)
a.uname=b.uname
a.server_id=b.server_id
a.pid=b.pid
a.can_recv=b.can_recv
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapItems/SuperMapBarrierItem",function(...) module(...,_SM"fodderBattle.mapView.mapItems.SuperMapBaseItem",_PS)
function ctor(a,b)
super.ctor(a,b)
a._itemDataTable={}
a.zOrderLv=g.superMapFodderConst.ITEM_ZORDR_LV.barrier
end
_B(_M,"canWalk",2843,"isBarrierItem",545,"getTypeFlag",19) end)
_R("game/modules/fodderBattle/mapView/mapItems/SuperMapBaseItem",function(...) module(...,_SU"tiledMap.mapItems.BaseMapItem",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",2442)
function ctor(a,b)
super.ctor(a,b)
a._proxy=SuperMapMapProxy:ins()
a._sinkEnd=true
if(a._tileObjectDto)then
a:setMapCoorDto(a._tileObjectDto.mapCoorDto)
local c=a._proxy:getItemsData()
local d=a._tileObjectDto:getConfigCoorId()
a.buildDb=g.databaseManager.superMapFodderBuilderReader:getRowById(a:getItemId())
end
end
_B(_M,"getTileObjectDto",74,"isBigItem",657,"isHomeBuild",658)
function isBranchBuild(a)return a._tileObjectDto:isBranchBuild()end
function isItemBuild(a)return a._tileObjectDto:isItemBuild()end
function isItemValid(a)
if not a:updateValid()then
return false
end
return true
end
_B(_M,"updateValid",8)
function _getDb(a)
local b=a.buildDb or g.databaseManager.superMapFodderBuilderReader:getRowById(a:getItemId())
return b
end
function getItemId(a)local b=a._tileObjectDto:getPlaceItemId()return b end
function getCityBuildID(a)local b=a._tileObjectDto:getCityBuildId()return b end
_B(_M,"_playAudio",2741,"resetInstance",6144,"_setInsOffset",7249,"getInsOffset",2731,"_setInsScale",3704,"_loadSpine",36,"getItemParticularZOrder",260,"canWalk",6,"canInterface",263,"_beforeInterface",8,"onInterface",36,"sinkTileOnCoor",5466,"getTypeFlag",20,"dispose",3209) end)
_R("game/modules/fodderBattle/mapView/mapItems/SuperMapBuilderItem",function(...) module(...,_SM"fodderBattle.mapView.mapItems.SuperMapBaseItem",_PS)
function ctor(a,b)super.ctor(a,b)a.zOrderLv=g.superMapFodderConst.ITEM_ZORDR_LV.builder end
_B(_M,"canInterface",8)
function canWalk(a,b)local c=a:_getDb()return c.auto_pass==1 end
_B(_M,"isBarrierItem",1486,"getTypeFlag",21)
function onInterface(a,b)
local c=a:_beforeInterface()
if(not c)then
return
end
local d=a:getItemId()
if d==1003 then
elseif d==1004 then
end
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapItems/factory/SuperMapItemFactory",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapBarrierItem=_RM"fodderBattle.mapView.mapItems.SuperMapBarrierItem"
SuperMapBuilderItem=_RM"fodderBattle.mapView.mapItems.SuperMapBuilderItem"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._itemTypes={
[g.superMapFodderConst.CC_ITEM_TYPE.barrier]=SuperMapBarrierItem,
[g.superMapFodderConst.CC_ITEM_TYPE.normal_buider]=SuperMapBuilderItem,
[g.superMapFodderConst.CC_ITEM_TYPE.base_camp]=SuperMapBuilderItem,
[g.superMapFodderConst.CC_ITEM_TYPE.start_point]=SuperMapBuilderItem,
[g.superMapFodderConst.CC_ITEM_TYPE.end_point]=SuperMapBuilderItem,
[g.superMapFodderConst.CC_ITEM_TYPE.fix_point]=SuperMapBuilderItem,
[g.superMapFodderConst.CC_ITEM_TYPE.item_point]=SuperMapBuilderItem,
}
end
_B(_M,"cloneItem",3425,"createItem",5473,"getObjIns",4675)
function getTmxObjectType(a,b)
local c=g.databaseManager.superMapFodderBuilderReader:getRowById(b).build_type
if(not c)then
Logger.showFatal(string.format("id为 %s 的cell没有找到对应的 cell_type",b))
return
end
return c
end end)
_R("game/modules/fodderBattle/mapView/mapProxy/SuperMapMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapNetwork=_RM"fodderBattle.SuperMapNetwork"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.network=SuperMapNetwork:ins()
a.isAutoBattle=false
a.reSendUserMarch=0
a.reSendUserMarchMax=3
a.reSendCartMarch=0
a.reSendCartMarchMax=3
a.configReader=g.databaseManager.clanContendFodderReader:getRowById(1)
end
_B(_M,"loginSuperMap",1246)
function getHostInfo(a)
local b=function(b,c)
a:loginConnect(b)
end
g.network:sendMsg(g.netConst.CS_CC_GETHOSTINFO_FODDER,b)
end
_B(_M,"loginConnect",3949)
function login(a)
if(a.login_result)then
local b=function(b,c)
a.loginCbFun(b,c)
end
local c=g.mainData.userdata.server_id
local d=g.mainData.userdata.pid
a.network:sendMsg(g.netConst.CS_CC_LOGININ_FODDER,b,{c,d})
else
g.alertSuspend:showAlert(lang("login_14"))
end
end
_B(_M,"toString",4)
function essentialData(a)return{g.mainData.superMapMapFodderData}end
function sendEnterMap(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_USER_ENTER_FODDER,
function(c,d)
if c.err==0 then
local e={
}
b(e)
else
a:dealRespErrCode(c.err)
end
end
)
end
function setMapIns(a,b)a._mapIns=b a._curMapData=g.mainData.superMapMapFodderData end
function getGuildBattleLog(a,b,c)
local d=function(c,d)
if c.err==0 then
a.RivalUserList=c.ret["RivalUserList"]
a.GuildUserList=c.ret["GuildUserList"]
b(c,d)
else
a:dealRespErrCode(c.err)
end
end
g.network:sendMsg(g.netConst.CS_CC_GET_BATTLE_LOG_FODDER,d,{c})
end
_B(_M,"getBattleLogUserDataByUid",5119,"mergeTable",5228)
function justPlay(a,b)
local c=function(c,d)
if c.err==0 then
a.userData.userSelfInfo.ReviveReduction=c.ReviveReduction or 0
if b then
b()
end
else
a:dealRespErrCode(c.err)
end
end
a.network:sendMsg(g.netConst.CS_CC_USER_REGISTER_FODDER,c)
end
function sendLeaveMap(a,b)
a.network:sendMsg(
g.netConst.CS_CC_USER_LEAVE_FODDER,
function(c,d)
if c.err==0 then
b()
if a.isAutoBattle then
a:setAutoCombat(false)
end
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendReborn(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REBORN_FODDER,
function(c,d)
if c.err==0 and b then
b()
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendChallenge(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_CHALLENGE_FODDER,
function(d,e)
if d.err==0 then
if c then
c()
end
if a.isAutoBattle and b==0 then
a:setAutoCombat(true)
else
a:setAutoCombat(false)
end
else
if a.isAutoBattle then
a:setAutoCombat(false)
end
a:dealRespErrCode(d.err)
end
end,
{b}
)
end
function sendGetMarchTime(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_GET_MARCH_TIME_FODDER,
function(b,d)
if b.err==0 and c then
c(b.ret)
else
a:dealRespErrCode(b.err)
end
end,
{b}
)
end
function dealRespErrCode(a,b)
local c=""
if b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarSelfInBattle then
c=lang("translate_3635")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarTargetInBattle then
c=lang("translate_3636")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarInProtectTime then
c=lang("translate_3637")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarCanNotFindPath then
c=lang("translate_3638")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarSameGuild then
c=lang("translate_3639")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarCanPVP then
c=lang("translate_3640")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarBuildHPLimit then
c=lang("translate_3641")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarMarchSpeedUpCD then
c=lang("translate_3642")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarMarchMinWalkLimit then
local d=g.databaseManager.clanContendReader:getRowById(1).minTime_walk
c=string.format(lang("translate_3643"),d)
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarTargetInMarch then
c=lang("translate_3644")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarTargetGameOver then
c=lang("translate_3645")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarSelfGameOver then
c=lang("translate_3646")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarTargetChgPos then
c=lang("translate_3647")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrGuildWarUseItemLimit then
c=lang("translate_4580")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrFodderBattleBranchHaveEnemys then
c=lang("translate_4581")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrFodderBattleBranchIsPicking then
c=lang("translate_4582")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrFodderBattleItemStateWrong then
c=lang("translate_4583")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrFodderBattleCartPathHaveChanged then
c=lang("translate_4584")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrFodderBattleOverSwitchPoint then
c=lang("translate_4585")
elseif b==g.superMapFodderConst.CC_ERR_CODE.ErrFodderBattleOverChallengeDistance then
c=lang("translate_4676")
else
c=lang("activity_actCode_3")
end
if b~=0 then
g.alertSuspend:showAlert(c)
end
end
function getSmallMapScaFactor(a)return 13.058 end
_B(_M,"getWorldMapScaFactor",11,"getMapBoundSize",534,"getSelfBuildInfo",2)
function getMapStartPos(a)
if a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()then
local b=g.databaseManager.clanContendFodderReader:getRowById(1)
local c=b.center
return ccp(c[1],c[2])
end
local d=g.mainData.superMapMapFodderData.userData
local e=d.userSelfInfo.BaseUserWarInfo
local f=a:getUserCurrentBuildId(d.userSelfInfo)
local h=g.tiledUtil:simplreKeyToCoor(f)
return h
end
function getSelfIsFight(a)
local b=g.mainData.superMapMapFodderData.battleData:getBattleList()
local c=a.userData.userSelfInfo.BaseUserInfo.Uid
for d,e in ipairs(b)do
if e.AtkUid==c or e.DefUid==c then
return true
end
end
return false
end
_B(_M,"getItemsMapObjectsDto",1217,"getItemsData",650)
function getAttackerAndDefanceQuene(a,b,c)
local d=g.mainData.superMapMapFodderData.userData
local e=g.mainData.legionCrossServerData:getGuildID()
local f,h=a.userData:getCarAttackerAndDefanceQuene(b,e)
if c then
f,h=a.userData:getAttackerAndDefanceQuene(b,e)
end
return f,h
end
function getRangeMapAttackerAndDefanceQuene(a,b,c)
local d=g.mainData.superMapMapFodderData.userData
local e=g.mainData.legionCrossServerData:getGuildID()
local f,h={},{}
if c then
f,h=a.userData:getRangeMapAttackerAndDefanceQueneByCoorIds(b,e)
end
return f,h
end
function getBuildFightQuene(a,b,c)
return g.mainData.superMapMapFodderData.battleData:getBattleListByCoorId(b,c)
end
function getBuildFightQueneRangeMap(a,b,c)
return g.mainData.superMapMapFodderData.battleData:getBattleListByCoorIdRangeMap(b,c)
end
function getAttackerAndDefanceQueneForThree(a,b)
local c=g.mainData.legionCrossServerData:getGuildID()
local d,e=a.userData:getCarAttackerAndDefanceQuene(b,c)
local f,h={},{}
for i=1,3 do
if d and d[i]then
local j={user=d[i]}
table.insert(f,j)
end
if e and e[i]then
local k={user=e[i]}
table.insert(h,k)
end
end
return f,h
end
function getBuildFightQueneForTwo(a,b)
local c=g.mainData.superMapMapFodderData.battleData:getBattleListByCoorId(0,b)
local d={}
for e=1,2 do
if c and c[e]then
local f={doBattleBeginArmyDto=c[e]}
table.insert(d,f)
end
end
return d
end
function getEnemyAttackInfo(a)
local b={}
b["type"]=g.superMapFodderConst.MAP_ACT_INFO.ENEMYATTACK_TYPE
local c=a.userData.userSelfInfo.BaseUserInfo.GuildId
local d=a:getItemsData()
local e=d:getCityBuildIDsByGuildId(c)
local f={}
for h,i in ipairs(e)do
f[i]=true
end
local j={}
for k,l in ipairs(a.userData:getAllUserListData())do
if l.BaseUserInfo.GuildId~=c and l.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
if f[l.BaseUserWarInfo.BaseMarch.TargetBuildId]then
local m=a.guildsData:getGuildInfoById(l.BaseUserInfo.GuildId)
table.insert(j,{userInfo=l,guildInfo=m})
end
end
end
b["listData"]=j
return b
end
function getWarSituationInfo(a)
local b=a.userData:getSelfBaseUserWarInfo()
local c=b.State
if c==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH then
return a:_gwusWatch()
elseif c==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
return a:_gwusMarch()
elseif c==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD then
return a:_gwusDead()
elseif c==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
return a:_gwusDefAtk()
else
return a:_gwusGameOver()
end
end
_B(_M,"_gwusWatch",2285)
function _gwusMarch(a)
local b={}
b["type"]=g.superMapFodderConst.MAP_ACT_INFO.MARCH_TYPE
return b
end
function _gwusDead(a)
local b={}
b["type"]=g.superMapFodderConst.MAP_ACT_INFO.REVIVING_TYPE
return b
end
function _gwusDefAtk(a)
local b={}
b["type"]=g.superMapFodderConst.MAP_ACT_INFO.STATIONED_TYPE
return b
end
_B(_M,"_gwusGameOver",2285,"setAutoBattle",580,"setAutoCombat",572)
function getAutoCombat(a)return a.autoCombat end
_B(_M,"autoAttackHandler",4768,"setPersonFightInfoData",7009,"getPersonFightInfoByUid",2783,"setAutoAttackItemData",1525)
function checkIsAttack(a,b,c,d)
local e=a.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local f=a.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local h=a:getSelfIsFight()
local i=true
if b.BuildHP<=0 then
if d then g.alertSuspend:showAlert(lang("translate_3641"))end
i=false
else
if e==b.BuildId then
local j=a.userData.userSelfInfo.BaseUserInfo.GuildId
if j~=b.GuildId then
if a.userData.userSelfInfo.BaseUserWarInfo.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
i=false
end
if h then
if d then g.alertSuspend:showAlert(lang("translate_3648"))end
i=false
end
if not b:isOccupied()then
if not a:isSameGuildForAttackQuene(j,c)then
if d then g.alertSuspend:showAlert(lang("translate_3640"))end
i=false
end
else
local k=b.BuildId
local l=b.GuildId
local m=a.userData:isEmptyForDefendQuene(k,l)
if not m then
if d then g.alertSuspend:showAlert(lang("translate_3649"))end
i=false
end
end
else
if d then g.alertSuspend:showAlert(lang("translate_3650"))end
i=false
end
end
end
return i
end
function getAutoCombat(a)return a.isAutoBattle and a.autoCombat end
function isSameGuildForAttackQuene(a,b,c)
local d=a.userData.userSelfInfo.BaseUserInfo.GuildId
for e,f in ipairs(c)do
local h=f.user
if h then
if d~=h.BaseUserInfo.GuildId and h.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
end
end
return true
end
function getCarList(a)
local b={}
local c={}
local d=g.mainData.superMapMapFodderData.fodderData:getMarchCarData()
for e,f in ipairs(d)do
if f.owner==1 then
b[#b+1]=f
end
if f.owner==2 then
c[#c+1]=f
end
end
return b,c
end
function canUseItemInfo(a,b,c)
local d=b.ItemBaseInfo.ItemTpl
if d==1 or d==3 then
if not c then
g.alertSuspend:showAlert(lang("translate_4586"))
return
end
local e,f=a:getCarList()
local h=f
if d==3 then
h=e
end
local i=g.mainData.superMapMapFodderData.fodderData:getFodderData(c)
if#h<=0 then
if d==1 then
g.alertSuspend:showAlert(lang("translate_4587"))
return
else
g.alertSuspend:showAlert(lang("translate_4588"))
return
end
elseif i.CartState~=g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
g.alertSuspend:showAlert(lang("translate_4589"))
return
end
elseif d==2 then
local j=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
if j.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(lang("translate_4590"))
return
end
local k=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo().BaseMarch.ServerMarchTimeArr
local l=k[#k]-g.timeManager:getServerTime()
local m=g.mainData.superMapFodderData:getMatchConfigDB()
if l<m.item_walk then
g.alertSuspend:showAlert(lang("translate_4591"))
return
end
elseif d==4 or d==5 then
local n=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
if n.State==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or
n.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or
n.State==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(lang("translate_4592"))
return
end
local o=g.mainData.superMapFodderData:getMatchConfigDB()
local p=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
if d==5 and p.Energy>=o.initial_energy then
g.alertSuspend:showAlert(lang("translate_4593"))
return
end
else
end
return true
end
function sendUseItem(a,b,c,d)
if not a:canUseItemInfo(b,c)then
return
end
a.network:sendMsg(
g.netConst.CS_ITEM_USE_FODDER,
function(b,c)
if b.err==0 and d then
d(b.ret)
else
a:dealRespErrCode(b.err)
end
end,
{b.ItemBaseInfo.ItemId,c}
)
end
function sendChangeBranch(a,b,c)
a.network:sendMsg(
g.netConst.CS_CHANGE_BRANCH_FODDER,
function(b,d)
if b.err==0 then
if c then c()end
else
a:dealRespErrCode(b.err)
end
end,
{b}
)
end
function sendCancelMarch(a)
a.network:sendMsg(
g.netConst.CS_CC_MARCH_CANCEL_FODDER,
function(b,c)
if b.err==0 then
else
a:dealRespErrCode(b.err)
end
end,
{}
)
end
function sendPickUp(a,b,c)
a.network:sendMsg(
g.netConst.CS_ITEM_PICK_FODDER,
function(b,d)
if b.err==0 then
if c then c(b.ret)end
else
a:dealRespErrCode(b.err)
end
end,
{b}
)
end
function getNewItem(a)
local b=g.mainData.superMapMapFodderData:getUserData()
local c=b.userSelfInfo:getUseItemId()
return g.mainData.superMapMapFodderData.propData:getPropData(c)
end
function setNewItem(a,b)
local c=g.mainData.superMapMapFodderData:getUserData()
c.userSelfInfo:setUseItemId(b)
end
function getPath(a,b,c)
local d=b
local e=a:getMapStartPos()
local f=MapCoorDto:new(e)
local g,h=c:interfaceWithCoor(f,d)
return g,h
end
function sendMoveToTile(a,b,c,d)
local e={}
local f,h=d:getPath(c)
if not f or not h then return end
for i,j in ipairs(h)do
local k=g.tiledUtil:simplreCoorToKey(j.coor)
table.insert(e,k)
end
local l=g.timeManager:getServerTime()
local m=0
a.network:sendMsg(
g.netConst.CS_CC_MARCH_FODDER,
function(f,h)
local i=l
local j=e
local k=g.timeManager:getServerTime()
if f.err==0 then
a.reSendUserMarch=0
print("sendStartEntityMove success")
elseif f.err~=0 then
d.sMap.userSystem._marchRouteManager:removePreviewRoute(b,true)
a.reSendUserMarch=a.reSendUserMarch+1
if a.reSendUserMarch<=a.reSendUserMarchMax then
print("sendStartEntityMove resend")
a:sendMoveToTile(b,c,d)
end
end
end,
{c.coorId,m,e}
)
end
function sendMoveToCart(a,b,c,d)
local e={}
local f=g.mainData.superMapMapFodderData.fodderData:getFodderData(c)
local h=f.BaseMarch.CurrentBuildId
local i=g.tiledUtil:simplreKeyToCoor(h)
local j=MapCoorDto:new(i)
local k,l=a:getPath(j,d)
if not k or not l then return end
for m,n in ipairs(l)do
local o=g.tiledUtil:simplreCoorToKey(n.coor)
table.insert(e,o)
end
local p=g.timeManager:getServerTime()
local q=0
a.network:sendMsg(
g.netConst.CS_CC_MARCH_FODDER,
function(f,h)
local i=p
local j=e
local k=g.timeManager:getServerTime()
if f.err==0 then
a.reSendCartMarch=0
print("sendStartEntityMove to Cart success")
elseif f.err~=0 then
d.userSystem._marchRouteManager:removePreviewRoute(b,true)
a.reSendCartMarch=a.reSendCartMarch+1
if a.reSendCartMarch<=a.reSendCartMarchMax then
print("sendStartEntityMove to Cart resend")
a:sendMoveToCart(b,c,d)
end
end
end,
{q,c,e}
)
end
function checkGoToTile(a,b)
local c=g.mainData.superMapMapFodderData:getUserData()
local d=c:getSelfBaseUserWarInfo()
local e=d.State
if e==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or e==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or e==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(lang("ui_4290"))
return
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.phase==g.superMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
g.alertSuspend:showAlert(lang("translate_4563"))
return
end
local f=a:getSelfIsFight()
if f then
g.alertSuspend:showAlert(lang("translate_4594"))
return
end
local h=c.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
local i=c.userSelfInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
if i==b.coorId and c.userSelfInfo.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(lang("translate_4595"))
return
end
if h==b.coorId then
g.alertSuspend:showAlert(lang("translate_4596"))
return
end
if c.userSelfInfo.BaseUserWarInfo.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH and
c.userSelfInfo.BaseUserWarInfo.State~=g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
g.alertSuspend:showAlert(lang("translate_4597"))
return
end
return true
end
function checkGoToCart(a,b)
local c=g.mainData.superMapMapFodderData:getUserData()
local d=c:getSelfBaseUserWarInfo()
local e=d.State
if e==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or e==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or e==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(lang("ui_4290"))
return
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.phase==g.superMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
g.alertSuspend:showAlert(lang("translate_4563"))
return
end
local f=a:getSelfIsFight()
if f then
g.alertSuspend:showAlert(lang("translate_4594"))
return
end
local h=g.mainData.superMapMapFodderData.fodderData:getFodderData(b)
if h.CartState~=g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
g.alertSuspend:showAlert(lang("translate_4598"))
return
end
if d.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
local i=d.BaseMarch
if i.CurrentCartId==h.CartId then
g.alertSuspend:showAlert(lang("translate_4599"))
return
end
if i.TargetCartId==h.CartId then
g.alertSuspend:showAlert(lang("translate_4600"))
return
end
end
return true
end
function isDaochaTile(a,b)
local c=g.databaseManager.superMapFodderRoadPathReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.superMapFodderRoadPathReader:getRowById(e)
if f.switch_tiled_cell and f.switch_tiled_cell[1]==b.x and f.switch_tiled_cell[2]==b.y then
return true,e,f.type
end
end
end
function getUserCurrentBuildId(a,b)
local c=b.BaseUserWarInfo.BaseMarch.CurrentBuildId
if b.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
c=b.BaseUserWarInfo.BaseMarch:getMarchCurrentBuildId()
end
if b.BaseUserWarInfo.BaseMarch:isInCart()then
local d=b.BaseUserWarInfo.BaseMarch.CurrentCartId
local e=g.mainData.superMapMapFodderData.fodderData:getFodderData(d)
c=e.BaseMarch.CurrentBuildId
end
return c
end
function getFodderCurrentBuildId(a,b)
local c=b.BaseMarch.CurrentBuildId
if b.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
c=b.BaseMarch:getMarchCurrentBuildId()
end
return c
end
function openUserFormationInfo(a,b)
local c=SuperMapTimeUtil:getCurPhases().phases
a.network:sendMsg(g.netConst.CS_GET_BATTLE_INFO,function(a,c)
if a.err~="close"then
local d={}
d.userInfo=b
d.allHeros={}
for e,f in pairs(a.allHeros)do
local h=g.databaseManager.heroReader:getRowById(f.htid)
if h.isProtagonist~=1 then
d.allHeros[#d.allHeros+1]=f
end
end
g.moduleManager.open(g.panelNameConst.superMapFormationInfoPanel,d)
end
end,{c,b.cg_uid})
end end)
_R("game/modules/fodderBattle/mapView/mapUtil/SuperMapUtil",function(...) module(...,seeall("lib.Class"),_PS)
function dealPathPn(a,b,c,d,e,f,h)
if(h)then
for i,j in pairs(h)do
if(not j:canWalk(false))then
e.noAcross=true
break
end
end
end
local k=b:getTilePicIdOnCoor(f)
if k==0 then
e.noAcross=true
else
local l=g.databaseManager.superMapFodderBuilderReader:getRowById(k)
if not l or l.auto_pass==0 then
e.noAcross=true
end
end
end end)
_R("game/modules/fodderBattle/mapView/maps/SuperMapSmallMapView",function(...) module(...,_SU"BaseUI",_PS)
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function dispose(a)
a:removeNoter()
if a.infoItem1 then
a.infoItem1:dispose()
end
if a.infoItem2 then
a.infoItem2:dispose()
end
if a.warnEffect then
a.warnEffect:removeFromParentAndCleanup(true)
a.warnEffect=nil
end
a:removeRes()
a:unscheduleUpdate()
super.dispose(a)
end
_B(_M,"createInstance",239,"loadRes",617,"removeRes",626)
function ctor(a,b)
super.ctor(a,b)
a:loadRes()
a.proxy=SuperMapMapProxy:ins()
a.mapSize=b.mapSize
a.mapInstance=b.mapInstance
a.curFreeReviveNum=nil
a.boundSize=a.proxy:getMapBoundSize()
a.scaFactor=a.proxy:getSmallMapScaFactor()
a.sx,a.sy=a:getPosition()
a:initLayout()
a:initView()
a:initData()
a:refreshItem()
a:addNoter()
a:scheduleUpdateWithPriorityLua(
function(b)
a:_updateCarRate(b)
end,
0
)
end
function initData(a)
a.userdata=g.mainData.superMapMapFodderData:getUserData()
a.itemsData=g.mainData.superMapMapFodderData:getItemsData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendReader:getRowById(1)
end
function addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a.refreshItem,a)
regNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a.regMapSca,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a.refreshItem,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_COORID_CHANGE,a._onCoorIdChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a._onCartCoorIdChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_NEW_CART,a._onNewCarAppear,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,a._onCartCoorIdChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a.refreshItem,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a.refreshItem,a)
end
function removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_COORID_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_COORID_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_NEW_CART,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_NEW_CART,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,a)
end
end
function _onCoorIdChange(a)a:changePosNode()end
function _onNewCarAppear(a,b)a.newCarId=b.data.fodderInfoDto.CartId a:_onCartCoorIdChange()end
function _onCartCoorIdChange(a)a:changePosNode()a:refreshItem()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_samll_map_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.zkx1,a.zky1=a.Image_zhankuang:getPosition()
a.carx,a.cary=a.Panel_info:getPosition()
a.Panel_small_map:setScaleY(0)
a.Panel_info:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.mapSwitch=false
a.Image_xiala:setVisible(not a.mapSwitch)
a.Image_shouqi:setVisible(a.mapSwitch)
a.infoSwitch=false
a.Image_xiala1:setVisible(not a.infoSwitch)
a.Image_shouqi1:setVisible(a.infoSwitch)
a.Image_carBg:setVisible(false)
a:refreshCartLine()
end
function _updateCarRate(a,b)
local c=g.mainData.superMapMapFodderData.fodderData:getMarchCarData()
for d=1,3 do
if c[d]then
local e=a[string.format("Panel_jindu%d",d)]:getContentSize().width
local f=c[d].OccupyPos
local h=g.databaseManager.clanContendFodderReader:getRowById(1)
a[string.format("Image_jindu%d",d)]:setPositionX(e/2+f*h.ratio[1]/100)
end
end
end
function refreshCartLine(a)
local b=g.mainData.superMapMapFodderData:getFodderData()
local c=b:getAllUserListData()
for d=1,5 do
a["Image_line"..d]:setVisible(false)
end
for e,f in ipairs(c)do
if f.CartId and f.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
local h=f.BaseMarch.PathId
if a["Image_line"..h]then
a["Image_line"..h]:setVisible(true)
end
end
end
end
function refreshCartPos(a)
local b=g.mainData.superMapMapFodderData:getFodderData()
local c=b:getAllUserListData()
for d=1,5 do
a["Image_cart"..d]:setVisible(false)
end
for e,f in ipairs(c)do
if f.CartId and f.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
local h=f.BaseMarch.PathId
if a["Image_cart"..h]then
local i=f.BaseMarch.CurrentBuildId
local j=a.mapInstance:getMap()
local k=j:getTilePos(i)
local l=ccp(k.x/a.scaFactor,k.y/a.scaFactor)
a["Image_cart"..h]:setPosition(l)
a["Image_cart"..h]:setVisible(true)
end
end
end
end
function battleBeginHandler(a,b)
local c=a.userdata:getSelfBaseUserWarInfo()
local d=c.State
if d~=g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
return
end
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK and a.proxy:getSelfIsFight()then
local e=b.data
if e.AtkUid==a.userSelfInfo.BaseUserInfo.Uid or e.DefUid==a.userSelfInfo.BaseUserInfo.Uid then
a.infoItem2:setData(a:gwusFight(e))
end
end
end
function gwusFight(a,b)
local c={}
c["type"]=g.superMapFodderConst.MAP_ACT_INFO.BATTLE_TYPE
c["BeginTime"]=b.BeginTime
return c
end
_B(_M,"battleEndHandler",4562)
function createTabEvent(a)
local b={}
b["Image_map"]=function(...)
a.isOpenMap=not a.isOpenMap
a:openSmallMap(a.isOpenMap)
a.mapSwitch=not a.mapSwitch
a.Image_xiala:setVisible(not a.mapSwitch)
a.Image_shouqi:setVisible(a.mapSwitch)
end
b["Image_zhankuang"]=function(...)
a.isOpenZK=not a.isOpenZK
a.Image_carBg:setVisible(a.isOpenZK)
a:openZhankuang(a.isOpenZK)
a.infoSwitch=not a.infoSwitch
a.Image_xiala1:setVisible(not a.infoSwitch)
a.Image_shouqi1:setVisible(a.infoSwitch)
end
for c=1,3 do
b[string.format("Button_pos%d",c)]=function()
local b=g.mainData.superMapMapFodderData.fodderData:getMarchCarData()[c]
if b then
a:onLocationCartPos(b)
end
end
end
return b
end
function createTabSound(a)
local b={}
b["Image_zhankuang"]=70
b["Image_map"]=70
return b
end
function setCurPhase(a,b,c,d)a:setVisible(true)end
function openSmallMap(a,b)
local c=((b)and{1}or{0})[1]
a.Panel_small_map:setScaleY(c)
if b then
local d=a.Panel_small_map:getContentSize()
a.Image_zhankuang:setPositionY(a.zky1-d.height-10)
a.Panel_info:setPositionY(a.cary-d.height-10)
else
a.Image_zhankuang:setPosition(ccp(a.zkx1,a.zky1))
a.Panel_info:setPositionY(a.cary)
end
end
function initView(a)
a:initSmallMap()
a:addTiledMapCamera()
a:refreshItem()
end
function refreshItem(a)
local b=g.mainData.superMapMapFodderData.fodderData:getMarchCarData()
for c=1,3 do
a[string.format("Panel_car%d",c)]:setVisible(c<=#b)
a.Image_carBg:setScaleY(1/3*#b)
if b[c]then
a[string.format("Label_carName%d",c)]:setText(b[c].BaseMarch:getFodderName())
a[string.format("Label_carNum%d",c)]:setText(b[c].BaseMarch:getDistanceNum())
local d,e=g.mainData.superMapMapFodderData.userData:getCarListByID(b[c].CartId)
local f="zhongliliangche"
if#d>#e then
f="jifangliangche"
elseif#d<#e then
f="difangliangche"
end
a[string.format("Image_carBg%d",c)]:loadTexture(string.format("jsonUI/uiSource/fodderBattle/%s.png",f))
if a.newCarId==b[c].CartId then
local h=a[string.format("Panel_effect%d",c)]
h:removeAllChildrenWithCleanup(true)
a.armature=g.uiEffectUtil:playArmatureOnce("fodderBattle_cartMessage",nil,ccp(0,0),0,h,1,function()
a.newCarId=nil
end)
end
a[string.format("Label_our%d",c)]:setText(#d)
a[string.format("Label_enemy%d",c)]:setText(#e)
end
end
a:refreshCartLine()
a:refreshCartPos()
end
function initSmallMap(a)
local b=CCSize(a.mapSize.width,a.mapSize.height)
local c=CCSize(b.width/a.scaFactor,b.height/a.scaFactor)
a.Panel_small_map:setContentSize(c)
local d=a.mapInstance:getMapScaRatio()
a.Panel_small_screen:setScale(d)
a:changePosNode()
end
_B(_M,"regMapSca",6077)
function onStateChange(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if e==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Image_dingwei:setVisible(false)
end
end
_B(_M,"onUserPosChange",588)
function changePosNode(a)
local b=g.mainData.superMapMapFodderData:getUserData()
local c=g.mainData.superMapMapFodderData:getItemsData()
local d=b.userSelfInfo
local e=d.BaseUserWarInfo.State
local f=d.BaseUserWarInfo.BaseMarch.CurrentBuildId
local h=d.BaseUserWarInfo.BaseMarch.TargetBuildId
a.Image_dingwei:setVisible(false)
if e==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
return
end
local i=f
if e==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
local j=a.mapInstance:getMap()
local k=j:getTilePos(i)
local l=ccp(k.x/a.scaFactor,k.y/a.scaFactor)
a.Image_dingwei:setPosition(l)
a.Image_dingwei:setVisible(true)
elseif e==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
if d.BaseUserWarInfo.BaseMarch:isInCart()then
local m=d.BaseUserWarInfo.BaseMarch.CurrentCartId
local n=g.mainData.superMapMapFodderData.fodderData:getFodderData(m)
i=n.BaseMarch.CurrentBuildId
end
local o=a.mapInstance:getMap()
local p=o:getTilePos(i)
local q=ccp(p.x/a.scaFactor,p.y/a.scaFactor)
a.Image_dingwei:setPosition(q)
a.Image_dingwei:setVisible(true)
end
end
function onLocationCartPos(a,b)
if b.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
local c=b.BaseMarch.CurrentBuildId
local d=g.tiledUtil:simplreKeyToCoor(c)
sendNotification(g.superMapFodderConst.CC_SET_LOCALIZATION,{coor=d})
end
end
_B(_M,"dealPosVec",7276,"addTiledMapCamera",1784,"openZhankuang",928,"moveHide",4652,"playEffect",8116,"refreshEffect",6690) end)
_R("game/modules/fodderBattle/mapView/maps/SuperMapTiledMap",function(...) module(...,_SU"tiledMap.tiledMapAdapter.TiledMapFodder",_PS)
SuperMapUtil=_RM"fodderBattle.mapView.mapUtil.SuperMapUtil"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
SuperMapItemFactory=_RM("fodderBattle.mapView.mapItems.factory.SuperMapItemFactory"):ins()
SuperMapBuilderEffectCpt=_RM"fodderBattle.mapView.mapComponent.SuperMapBuilderEffectCpt"
UserEntitySystem=_RM"fodderBattle.mapView.mapComponent.route.UserEntitySystem"
FodderEntitySystem=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderEntitySystem"
PropEntitySystem=_RM"fodderBattle.mapView.mapComponent.prop.PropEntitySystem"
SuperMapItemInfoCpt=_RM"fodderBattle.mapView.mapComponent.SuperMapItemInfoCpt"
MarchRouteManager=_RM"fodderBattle.mapView.mapComponent.route.MarchRouteManager"
function ctor(a)
super.ctor(a)
a._proxy=SuperMapProxy:ins()
a:_addNoter()
end
_B(_M,"_addNoter",2,"_removeNoter",2)
function initMapTiles(a,b)
super.initMapTiles(a,b)
a:initBuilderInfoCpt()
a:initMarchRouteManager()
a:initUserEntitySystem()
a:initFodderEntitySystem()
a:initPropEntitySystem()
end
_B(_M,"setBrightTileInfo",3424)
function _addConfigItem(a,b)
local c=g.databaseManager.superMapFodderBuilderReader:getRowById(b:getPlaceItemId())
local d={
tileObjectDto=b,
isSmall=false,
imgName=c.build_res
}
if b:canInterface()then
local e=1
end
local f=SuperMapItemFactory:createItem(d)
for h,i in pairs(f)do
if(i:isItemValid())then
a:createAndAddNewItemToMap(i,b)
a:setItemLocalZOrder(i,b.mapCoorDto)
else
i:dispose()
end
end
end
_B(_M,"createAndAddNewItemToMap",1264,"setItemLocalZOrder",103,"checkIsInterFace",5235)
function getExclusiveCoorArr(a)
local b=g.mainData.superMapMapFodderData.guildsData
local c=b:getEnemyGuildInfo()
local d=c:getGuildHomeCoorArr()
return d
end
function interfaceWithCoor(a,b,c)
local d=true
local e=b.coor
local f=c.coor
local h=a:getItemFromMap(c.coor)
local i=g.mainData.superMapMapFodderData.guildsData
local j=i:getEnemyGuildInfo()
local k=j:isInSelfGuildCoorArr(c.coor)
if k then
g.alertSuspend:showAlert(lang("translate_4579"))
return false
end
if h then
for l,m in pairs(h)do
m:sinkTileOnCoor()
end
if not a:checkIsInterFace(h)then
Logger.showTrace("没交互 & 不能走")
return false
end
else
local n=a._map:getTilePicIdOnCoor(f)
if n==0 then
return false
else
local o=g.databaseManager.superMapFodderBuilderReader:getRowById(n)
if not o or o.auto_pass==0 then
return false
end
end
end
local p,q=a:getPath(e,f,nil)
if h then
a:onInterfaceItem(h,p)
end
return true,p
end
function onInterfaceItem(a,b)
for c,d in pairs(b)do
if d:canInterface()then
d:onInterface()
return
end
end
end
function _dealPnFunc(a,b,c,d,e,f)SuperMapUtil:dealPathPn(a._map,b,c,d,e,f)end
_B(_M,"isBlokingExit",250,"getAdaptMapBound",7966)
function initBuilderInfoCpt(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapFodderConst.ITEM_ZORDR_LV.builder
a.builderInfoCpt=SuperMapItemInfoCpt:new(c)
a._map:addChild(a.builderInfoCpt)
a._map:reorderChild(a.builderInfoCpt,d)
end
function initUserEntitySystem(a)
local b={
mapIns=a
}
local c=a._map:getTileMaxZOrder()+g.superMapFodderConst.ITEM_ZORDR_LV.route
a.userSystem=UserEntitySystem:new(b)
a._map:addChild(a.userSystem)
a._map:reorderChild(a.userSystem,c)
end
function initFodderEntitySystem(a)
local b={
mapIns=a,
mapScene=a.mapScene
}
local c=a._map:getTileMaxZOrder()+g.superMapFodderConst.ITEM_ZORDR_LV.route
a.fodderSystem=FodderEntitySystem:new(b)
a._map:addChild(a.fodderSystem)
a._map:reorderChild(a.fodderSystem,c)
end
function initMarchRouteManager(a)
a.marchRouteManager=MarchRouteManager:new({
parent=a._map,
mapIns=a,
})
end
function initPropEntitySystem(a)
local b={
mapIns=a,
}
local c=a._map:getTileMaxZOrder()+g.superMapFodderConst.ITEM_ZORDR_LV.prop
a.propSystem=PropEntitySystem:new(b)
a._map:addChild(a.propSystem)
a._map:reorderChild(a.propSystem,c)
end
function onMapScaling(a,b,c)
sendNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,{oldSca=b,newSca=c})
end
function initTileColorCpt(a)
local b={
smTiledMapIns=a,
}
local c=a._map:getTileMaxZOrder()+g.superMapFodderConst.ITEM_ZORDR_LV.mark
a.tileColorCpt=SuperMapTileColorCpt:new(b)
a._map:addChild(a.tileColorCpt)
a._map:reorderChild(a.tileColorCpt,c)
end
function initUserMarch(a)
local b=g.mainData.superMapMapFodderData.userData:getMarchUsersData()
for c,d in pairs(b)do
if d.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
local e={
data={
uid=c,
guildId=d.BaseUserInfo.GuildId,
marchDto=d.BaseUserWarInfo.BaseMarch
}
}
a:addRouteFinder(e)
end
end
end
_B(_M,"setlocalization",4138)
function dispose(a)
a:_removeNoter()
a._proxy=nil
if a.tileColorCpt then
a.tileColorCpt:dispose()
a.tileColorCpt=nil
end
if a.builderEffectCpt then
a.builderEffectCpt:dispose()
a.builderEffectCpt=nil
end
if a.userSystem then
a.userSystem:dispose()
a.userSystem=nil
end
if a.fodderSystem then
a.fodderSystem:dispose()
a.fodderSystem=nil
end
if a.propSystem then
a.propSystem:dispose()
a.propSystem=nil
end
if a.marchRouteManager then
a.marchRouteManager:dispose()
a.marchRouteManager=nil
end
if a.builderInfoCpt then
a.builderInfoCpt:dispose()
a.builderInfoCpt=nil
end
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapClickBuildingInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingInfoCell=_RM"fodderBattle.mapView.cells.SuperMapClickBuildingInfoCell"
SuperMapClickBuildingBattleCell=_RM"fodderBattle.mapView.cells.SuperMapClickBuildingBattleCell"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function ctor(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
sendNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,false)
end
function getName(a)return g.panelNameConst.superMapFodderBattleClickBuildingInfoPanel end
function addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,a.gotoBattleList,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a.refreshAllQuene,a)
end
function removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a)
end
end
_B(_M,"initData",6075)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_fb")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_attack]=function()a:tabsHandler(1)end
b[a.Button_defense]=function()a:tabsHandler(2)end
b[a.Button_battle]=function()a:tabsHandler(3)end
local c={}
c[a.Button_attack]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_defense]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_battle]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
local d={a.Button_attack,a.Button_defense,a.Button_battle}
a.Button_attack:setTitleOffsetPosition(ccp(0,-10))
a.Button_defense:setTitleOffsetPosition(ccp(0,-10))
a.Button_battle:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(d[a.tabIndex])
a:tabsHandler(a.tabIndex)
end
function tabsHandler(a,b)
a.tabIndex=b
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
print("_cellBenefitCreater====",b,a.coorId,a.isCoor)
local c,d=a._proxy:getAttackerAndDefanceQuene(a.coorId,a.isCoor)
if b==1 then
a._listViewAdapter:resetData(c)
elseif b==2 then
a._listViewAdapter:resetData(d)
else
local e=0
if a.isCoor then
e=1
end
a.fightQuene=a._proxy:getBuildFightQuene(e,a.coorId)
a._listViewAdapter:regCellCreater(a._battleCellBenefitCreater,a)
a._listViewAdapter:resetData(a.fightQuene)
end
end
_B(_M,"initList",4833,"_battleCellBenefitCreater",4091,"_cellBenefitCreater",4092,"gotoBattleList",1692,"refreshAllQuene",614)
function dispose(a)
a.tabButtons:dispose()
a._listViewAdapter:dispose()
sendNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,true)
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapClickBuildingInfoRangeMapPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingInfoRangeMapCell=_RM"fodderBattle.mapView.cells.SuperMapClickBuildingInfoRangeMapCell"
SuperMapClickBuildingBattleCell=_RM"fodderBattle.mapView.cells.SuperMapClickBuildingBattleCell"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
UserEntityVisionManager=_RM"fodderBattle.mapView.mapComponent.route.UserEntityVisionManager"
function ctor(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a.visionIns=UserEntityVisionManager:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
sendNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,false)
end
function getName(a)
return g.panelNameConst.superMapFodderBattleClickBuildingInfoRangeMapPanel
end
function addNoter(a)
regNotification(g.superMapFodderConst.CC_NOTE_REFRESH_VISION,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,a.gotoBattleList,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a.refreshAllQuene,a)
end
function removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_NOTE_REFRESH_VISION,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_REFRESH_VISION,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a)
end
end
function onVisionChange(a)a:refreshAllQuene()end
function _onCoorIdChange(a)a:refreshAllQuene()end
_B(_M,"initData",6075)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_fb_range")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_attack]=function()a:tabsHandler(1)end
b[a.Button_defense]=function()a:tabsHandler(2)end
b[a.Button_battle]=function()a:tabsHandler(3)end
local c={}
c[a.Button_attack]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_defense]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_battle]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
local d={a.Button_attack,a.Button_defense,a.Button_battle}
a.Button_attack:setTitleOffsetPosition(ccp(0,-10))
a.Button_defense:setTitleOffsetPosition(ccp(0,-10))
a.Button_battle:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(d[a.tabIndex])
a:tabsHandler(a.tabIndex)
end
function tabsHandler(a,b)
a.tabIndex=b
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
print("_cellBenefitCreater====",b,a.coorId,a.isCoor)
if not a.visionIns then return end
local c=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
local d=a.visionIns:getVisionByUid(c)
local e=a.visionIns:getVisionByCoorId(a.coorId)
local f=a.visionIns:getCoorIdsFromVisionTb(d.coors)
local h=a.visionIns:getCoorIdsFromVisionTb(e)
local i=a.visionIns:excludeSelfCoor(h,f)
local j,k=a._proxy:getRangeMapAttackerAndDefanceQuene(f,a.isCoor)
local l,m=a._proxy:getRangeMapAttackerAndDefanceQuene(i,a.isCoor)
if b==1 then
a.Panel_duilie:setVisible(true)
a.Panel_war:setVisible(false)
a._listViewAdapter:resetData(j)
a._listViewAdapter_2:resetData(l)
a.Label_duilie_title2:setText(lang("ui_5225"))
a.Label_duilie_title3:setText(lang("translate_4665"))
elseif b==2 then
a.Panel_duilie:setVisible(true)
a.Panel_war:setVisible(false)
a._listViewAdapter:resetData(k)
a._listViewAdapter_2:resetData(m)
a.Label_duilie_title2:setText(lang("translate_4666"))
a.Label_duilie_title3:setText(lang("translate_4667"))
else
local n=0
if a.isCoor then
n=1
end
a.Panel_duilie:setVisible(false)
a.Panel_war:setVisible(true)
a.fightQuene=a._proxy:getBuildFightQueneRangeMap(n,f)
a._listViewAdapter_3:resetData(a.fightQuene)
end
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_duilie,nil,123,5,1,697,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
a._listViewAdapter_2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_2:regUI(a.ListView_duilie2,nil,123,5,1,697,0)
a._listViewAdapter_2:regCellCreater(a._cellBenefitCreater_2,a)
a._listViewAdapter_3=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_3:regUI(a.ListView_war,nil,123,5,1,697,0)
a._listViewAdapter_3:regCellCreater(a._battleCellBenefitCreater,a)
end
_B(_M,"_battleCellBenefitCreater",4091)
function _cellBenefitCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapClickBuildingInfoCell")
if b~=nil then
return b
end
b=SuperMapClickBuildingInfoRangeMapCell:new()
b:setCellType("SuperMapClickBuildingInfoCell")
return b
end
function _cellBenefitCreater_2(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapClickBuildingInfoCell_2")
if b~=nil then
return b
end
b=SuperMapClickBuildingInfoRangeMapCell:new()
b:setCellType("SuperMapClickBuildingInfoCell_2")
return b
end
_B(_M,"gotoBattleList",1692,"refreshAllQuene",614)
function dispose(a)
if a.tabButtons then a.tabButtons:dispose()end
if a._listViewAdapter then a._listViewAdapter:dispose()end
if a._listViewAdapter_2 then a._listViewAdapter_2:dispose()end
if a._listViewAdapter_3 then a._listViewAdapter_3:dispose()end
if a.removeNoter then a:removeNoter()end
sendNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,true)
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapClickBuildingPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingCell_1=_RM"fodderBattle.mapView.cells.SuperMapClickBuildingCell_1"
SuperMapClickBuildingCell_2=_RM"fodderBattle.mapView.cells.SuperMapClickBuildingCell_2"
_B(_M,"ctor",5716)
function addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.battleBegin,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a.updateCarInfo,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a.close,a)
end
function removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_MONSTER_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_MONSTER_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_RECERVE_REWARD,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_RECERVE_REWARD,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_ARRIVE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a)
end
end
function getName(a)return g.panelNameConst.superMapFodderBattleClickBuildingPanel end
function initData(a,b)
a.data=b
a.cartId=b.cartId
a.mapIns=b.mapIns
a.userData=g.mainData.superMapMapFodderData.userData
a.selfInfo=a.userData:getSelfInfo()
a.fodderInfoDto=g.mainData.superMapMapFodderData.fodderData:getFodderData(a.cartId)
a.baseUserWarInfo=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
a.configReader=g.databaseManager.clanContendFodderReader:getRowById(1)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_fb")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_attack=a.panel:getUIByName("Panel_attack")
a.Panel_defense=a.panel:getUIByName("Panel_defense")
a.Panel_fight=a.panel:getUIByName("Panel_fight")
a.Button_attack=a.panel:getUIByName("Button_attack")
a.Button_xingjun=a.panel:getUIByName("Button_xingjun")
a.Button_xingjunzhong=a.panel:getUIByName("Button_xingjunzhong")
a.ListView_attack=a.panel:getUIByName("ListView_attack")
a.ListView_defense=a.panel:getUIByName("ListView_defense")
a.ListView_fight=a.panel:getUIByName("ListView_fight")
a.Label_difang=a.panel:getUIByName("Label_difang")
a.Label_wofang=a.panel:getUIByName("Label_wofang")
a.Label_sulv=a.panel:getUIByName("Label_sulv")
a.Image_jindu=a.panel:getUIByName("Image_jindu")
a.Image_13=a.panel:getUIByName("Image_13")
a.Image_13:setVisible(false)
a.Panel_jindu=a.panel:getUIByName("Panel_jindu")
a.Image_jindu_di=a.panel:getUIByName("Image_jindu_di")
a.winAni=g.uiEffectUtil:playArmature("fodderBattle_win","fodderBattle_win",ccp(0,0),0,a.Image_jindu_di,0)
a.loseAni=g.uiEffectUtil:playArmature("fodderBattle_enemy","fodderBattle_enemy",ccp(0,0),0,a.Image_jindu_di,0)
a.Label_fen=a.panel:getUIByName("Label_fen")
a.Label_guishu=a.panel:getUIByName("Label_guishu")
a:attackList()
a:defenseList()
a:fightList()
a:setListData()
a:setButtonState()
a:updateCarInfo()
a:scheduleUpdateWithPriorityLua(
function(b)
a:_updateCarRate(b)
end,
0
)
end
function _updateCarRate(a,b)
local c=a.Panel_jindu:getContentSize().width
local d=a.fodderInfoDto.OccupyPos
local e=a.fodderInfoDto.OccupySpeed
local f=a.fodderInfoDto.owner
local g=d==c/2
local h=d==0
local i={lang("translate_1891"),lang("translate_1892"),lang("ui_5172")}
a.Label_guishu:setText(i[f])
a.Label_sulv:setText(string.format("%s/s",math.abs(e)))
a.Image_jindu:setPositionX(c/2+d)
a.winAni:setVisible(e>0)
a.loseAni:setVisible(e<0)
end
function updateCarInfo(a)
local b,c=g.mainData.superMapMapFodderData.userData:getCarListByID(a.cartId)
local d=#c
local e=#b
local f=a.fodderInfoDto.BaseMarch:getDistanceNum()
a.Label_difang:setText(d)
a.Label_wofang:setText(e)
a.Label_fen:setText(f)
end
_B(_M,"updateRed",2)
function _lessTimerChangeFunc(a,b)
if not a.baseUserWarInfo.BaseMarch:isMarchCD()and not a.baseUserWarInfo.BaseMarch:isLimitMarch()then
else
end
return g.timeUtil:getTimeString(b)
end
_B(_M,"_lessTimerComplete",168,"removeTime",2120)
function battleBegin(a,b)
local c=b.data
if c.DefUid==a.selfInfo.BaseUserInfo.Uid or c.AtkUid==a.selfInfo.BaseUserInfo.Uid then
end
a:refreshAllQuene()
end
function refreshAllQuene(a)
a:setListData()
a:setButtonState()
a:updateCarInfo()
end
function setListData(a)
a.attQuene,a.defQuene=a._proxy:getAttackerAndDefanceQueneForThree(a.cartId)
a.fightQuene=a._proxy:getBuildFightQueneForTwo(a.cartId)
a.attack_listViewAdapter:resetData(a.attQuene)
a.defense_listViewAdapter:resetData(a.defQuene)
a.fight_listViewAdapter:resetData(a.fightQuene)
end
_B(_M,"attackList",4848,"defenseList",4851,"fightList",4853,"attackListCellBenefitCreater",4100,"defenseListCellBenefitCreater",4101,"fightListCellBenefitCreater",4102)
function openBuildingInfo(a,b)
g.moduleManager.open(g.panelNameConst.superMapFodderBattleClickBuildingInfoPanel,{coorId=a.cartId,tabId=b,isCoor=false})
end
function createTabEvent(a)
local b={}
b["Panel_attack"]=function(...)
a:openBuildingInfo(1)
end
b["Panel_defense"]=function(...)
a:openBuildingInfo(2)
end
b["Panel_fight"]=function(...)
a:openBuildingInfo(3)
end
b["Button_xingjun"]=function(...)
local b=a._proxy:checkGoToCart(a.cartId)
if not b then
return
end
local c=function()
end
local d=a.selfInfo.BaseUserInfoDto.Uid
a._proxy:sendMoveToCart(d,a.cartId,a.mapIns)
end
b["Button_attack"]=function(...)
a:openBuildingInfo(1)
end
return b
end
function createTabSound(a)
local b={}
b["Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_defense"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_xingjun"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"isSameGuildForAttackQuene",5976)
function setButtonState(a)
a.Button_xingjun:setVisible(false)
a.Button_xingjunzhong:setVisible(false)
a.Button_attack:setVisible(false)
local b=a.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentCartId
local c=a.userData:getSelfBaseUserWarInfo().BaseMarch.TargetCartId
local d=a._proxy:getSelfIsFight()
if b~=a.cartId then
if c==a.cartId and a.userData:getSelfBaseUserWarInfo().State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
a.Button_xingjunzhong:setVisible(true)
a.Button_xingjunzhong:setTouchEnabled(false)
g.util:shader(a.Button_xingjunzhong,1,true)
elseif a.cartId and not d then
a.Button_xingjun:setVisible(true)
a.Button_xingjun:setTouchEnabled(true)
g.util:shader(a.Button_xingjun,0,true)
else
a.Button_xingjun:setVisible(true)
a.Button_xingjun:setTouchEnabled(false)
g.util:shader(a.Button_xingjun,1,true)
end
else
local e,f=a._proxy:getAttackerAndDefanceQuene(a.cartId,false)
if a.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK and not d
and#e>0 then
a.Button_attack:setVisible(true)
a.Button_attack:setTouchEnabled(true)
g.util:shader(a.Button_attack,0,true)
else
a.Button_attack:setVisible(true)
a.Button_attack:setTouchEnabled(false)
g.util:shader(a.Button_attack,1,true)
end
end
end
function dispose(a)
a:removeNoter()
a.attack_listViewAdapter:dispose()
a.defense_listViewAdapter:dispose()
a.fight_listViewAdapter:dispose()
sendNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,true)
a._proxy=nil
a:removeTime()
a:unscheduleUpdate()
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapClickBuildingPanel_2",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
SuperMapMapProxy=require("game.modules.fodderBattle.mapView.mapProxy.SuperMapMapProxy")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require("game.modules.fodderBattle.mapView.cells.SuperMapClickBuildingCell1_2")
SuperMapClickBuildingCell_2=require("game.modules.fodderBattle.mapView.cells.SuperMapClickBuildingCell2_2")
function ctor(self,options,data)super.ctor(self,options,data)self._proxy=SuperMapMapProxy:ins()self:initData(data)
self:initLayout()self:addNoter()self:setOutSideClose(true,true,true)sendNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,false)
end function addNoter(self)regNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.superMapFodderConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)
regNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,self.gotoBattleList,self)end
function removeNoter(self)if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,self)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,self)then
removeNotification(g.superMapFodderConst.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_HP_CHANGE,self)end if hasNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,self)then
removeNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST,self)end end
function getName(self)return g.panelNameConst.superMapFodderBattleClickBuildingPanel_2 end
function initData(self,data)self.data=data self.userData=g.mainData.superMapMapFodderData.userData self.selfInfo=self.userData:getSelfInfo()
self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()
self.configReader=g.databaseManager.clanContendReader:getRowById(1)end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_clanContend_click_build2")self:addWidget(self.panel)
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.Panel_touch=self.panel:getUIByName("Panel_touch")
self.Panel_attack=self.panel:getUIByName("Panel_attack")self.Panel_defense=self.panel:getUIByName("Panel_defense")
self.Panel_fight=self.panel:getUIByName("Panel_fight")self.Label_time=self.panel:getUIByName("Label_time")
self.Label_xue=self.panel:getUIByName("Label_xue")self.ProgressBar_xue=self.panel:getUIByName("ProgressBar_xue")
self.Label_fen=self.panel:getUIByName("Label_fen")self.Image_tipsBg=self.panel:getUIByName("Image_tipsBg")
self.Image_open=self.panel:getUIByName("Image_open")self.Button_jiasu=self.panel:getUIByName("Button_jiasu")
self.Button_attack=self.panel:getUIByName("Button_attack")self.Button_cd=self.panel:getUIByName("Button_cd")
self.Button_xingjun=self.panel:getUIByName("Button_xingjun")self.ListView_attack=self.panel:getUIByName("ListView_attack")
self.ListView_defense=self.panel:getUIByName("ListView_defense")self.ListView_fight=self.panel:getUIByName("ListView_fight")
self:initTime()self:updateTime()self:updateScore()self:updateBlood()self:attackList()self:defenseList()
self:fightList()self:setListData()self:setButtonState()self:setSelectBtnState()end
function initTime(self)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self.itemData.BuildId if self.isConnect~=0 and curBuildId~=self.itemData.BuildId then
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))
end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end
function updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()
self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
local isFight,BeginTime=self._proxy:getSelfIsFight()if isFight then local nowTime=g.timeManager:getServerTime()
local residue_time=BeginTime+self.configReader.attackBuild_time-nowTime self:addTime(residue_time)end end
end function addTime(self,residue_time)self:removeTime()self._timeLblAdapter=LessTimeLabelAdapter:new()
self._timeLblAdapter:regInfo(self.Label_time,self._lessTimerChangeFunc,self,self._lessTimerComplete,self)
self._timeLblAdapter:setLessTime(residue_time)end
function _lessTimerChangeFunc(self,sec)if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)else g.util:shader(self.Button_jiasu,1,true)
end return g.timeUtil:getTimeString(sec)end
function _lessTimerComplete(self)self:removeTime()end
function removeTime(self)if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter=nil
end end function updateScore(self)local db=self.itemData:getDb()self.Label_fen:setText(db.build_integral)
end function updateBlood(self)local curBlood=self.itemData.BuildHP local totalBlood=self.itemData:getDb().build_blood
self.Label_xue:setText(string.format("%s/%s",curBlood,totalBlood))self.ProgressBar_xue:setPercent(curBlood/totalBlood*100)
end function battleBegin(self,noter)local BattleArmy=noter.data if BattleArmy.DefUid==self.selfInfo.BaseUserInfo.Uid or BattleArmy.AtkUid==self.selfInfo.BaseUserInfo.Uid then
self:updateTime()end self:refreshAllQuene()end
function refreshAllQuene(self)self:setListData()self:setButtonState()end
function setListData(self)self.attQuene,self.defQuene=self._proxy:getAttackerAndDefanceQueneForThree(self.itemData)
self.fightQuene=self._proxy:getBuildFightQueneForTwo(self.itemData)self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)
self.attack_listViewAdapter:resetData(self.attQuene)self.defense_listViewAdapter:resetData(self.defQuene)
self.fight_listViewAdapter:resetData(self.fightQuene)end
function attackList(self)self.attack_listViewAdapter=ListViewWithBaseCellAdapter:new()self.attack_listViewAdapter:regUI(self.ListView_attack,nil,124,5,1,366,0)
self.attack_listViewAdapter:regCellCreater(self.attackListCellBenefitCreater,self)end
function defenseList(self)self.defense_listViewAdapter=ListViewWithBaseCellAdapter:new()self.defense_listViewAdapter:regUI(self.ListView_defense,nil,124,5,1,366,0)
self.defense_listViewAdapter:regCellCreater(self.defenseListCellBenefitCreater,self)end
function fightList(self)self.fight_listViewAdapter=ListViewWithBaseCellAdapter:new()self.fight_listViewAdapter:regUI(self.ListView_fight,nil,124,5,1,366,0)
self.fight_listViewAdapter:regCellCreater(self.fightListCellBenefitCreater,self)end
function attackListCellBenefitCreater(self)local cell=self.attack_listViewAdapter:getCellByCellTypeFromPool("attackList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_2:new()cell:setCellType("attackList")
return cell end function defenseListCellBenefitCreater(self)local cell=self.defense_listViewAdapter:getCellByCellTypeFromPool("defenseList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_2:new()cell:setCellType("defenseList")
return cell end function fightListCellBenefitCreater(self)local cell=self.fight_listViewAdapter:getCellByCellTypeFromPool("fightList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_1:new()cell:setCellType("fightList")
return cell end function gotoBattleList(self,noter)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=3})
end function createTabEvent(self)local tab={}tab["Panel_attack"]=function(...)local data=self.data self:close()
g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)
local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=2})
end tab["Panel_fight"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=3})
end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang("translate_3662"))
return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
g.alertSuspend:showAlert(lang("translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then
g.alertSuspend:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end
self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)
self:setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendReader:getRowById(2)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local configReader=g.databaseManager.clanContendReader:getRowById(2)
local walk_spend=g.mainData.fodderBattleData:getSpeedUpCost()local text=string.format(lang("translate_3664"),walk_spend)
local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local configReader=g.databaseManager.clanContendReader:getRowById(2)
local text=string.format(lang("translate_3663"),configReader.minTime_walk)g.alertSuspend:showAlert(text)
return end if not self:checkGoldNumFull(walk_spend)then return end g.util:shader(self.Button_jiasu,1,true)
local cbFun=function()g.mainData.userdata:delGoldRecharge(walk_spend)self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))
AudioEngine.playEffectByID(787)end self._proxy:sendMarchSpeedUp(cbFun)end local cancleCallback=function()
end local timeDes=lang("ui_4218")local time=self.baseUserWarInfo.BaseMarch:getMarchResidue()g.alertManager:showTimeAlerTips("functionKey_superMap_marchAcc_timeTips",text,confirmCallback,cancleCallback,timeDes,time)
else g.alertSuspend:showAlert(lang("translate_3642"))end end tab["Button_attack"]=function(...)if not self._proxy:checkIsAttack(self.itemData,self.attQuene,true)then return end
if self._proxy:getAutoCombat()then return end if self._proxy.isAutoBattle then self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)
self:autoAttackHandler()else self:attackHandler()end end return tab end
function createTabSound(self)local tab={}tab["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN tab["Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Panel_defense"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Panel_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_jiasu"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_xingjun"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end
function autoAttackHandler(self)self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)
self._proxy:autoAttackHandler()end
function attackHandler(self)local cbFun=function()AudioEngine.playEffectByID(785)self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end self._proxy:sendChallenge(0,cbFun)end
function checkGoldNumFull(self,gold)if g.mainData.userdata.gold>=gold then return true else g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})
return false end end function isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.BaseUserInfo.GuildId
for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
return false end end end return true end
function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)
self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then
self.Image_tipsBg:setVisible(true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)
else local isFight=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
if targetBuildId==self.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)
else self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)
g.util:shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.userSelfInfo.BaseUserInfo.GuildId
if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self._proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end else local buildid=self.itemData.BuildId
local guildId=self.itemData.GuildId local isEmpty=self.userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)
else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end end
function setSelectBtnState(self)if self._proxy.isAutoBattle then self.Image_open:setVisible(true)else
self.Image_open:setVisible(false)end end
function dispose(self)self:removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()
self.fight_listViewAdapter:dispose()sendNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil
self:removeTime()super.dispose(self)end
end end,true)
_R("game/modules/fodderBattle/mapView/panels/SuperMapEnemyAttackPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnemyAttackCell=_RM"fodderBattle.mapView.cells.SuperMapEnemyAttackCell"
_B(_M,"dispose",1271,"ctor",4957,"initLayout",3438,"initList",4836,"_cellBenefitCreater",4093)
function getName(a)return g.panelNameConst.superMapFodderBattleEnemyAttackPanel end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapFightReportPersonPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportPersonCell=_RM"fodderBattle.mapView.cells.SuperMapFightReportPersonCell"
_B(_M,"dispose",1271,"ctor",5679,"initListData",6537,"initLayout",5357,"initlist",4834,"cellBenefitCreater",4094,"resetData",931,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.superMapFodderBattleFightReportPersonPanel end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapFightReportTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapFightReportTeamCell=_RM"fodderBattle.mapView.cells.SuperMapFightReportTeamCell"
_B(_M,"dispose",1271)
function ctor(a,b,c)
local d=SuperMapTimeUtil:getCurPhases().phases
c=c or d
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
local e=function(b,c)
a:initLayout()
a:initlist()
a:setOutSideClose(true)
a:resetData(b["ret"])
end
a._proxy:getGuildBattleLog(e,c)
end
_B(_M,"initLayout",5361,"initlist",4835,"cellBenefitCreater",4095,"resetList",1800,"resetData",6806,"getUserKillNum",5283,"userExListSort",6214,"createTabEvent",533,"createTabSound",37)
function getName(a)return g.panelNameConst.superMapFodderBattleFightReportTeamPanel end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapFormationInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
HeadIcon=_RU"headIcon.headIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
function ctor(a,b,c)
super.ctor(a,b,c)
a.data=c or{}
a._proxy=SuperMapMapProxy:ins()
a:initLayout()
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_SL_SHENGLIMIANBAN)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fodder_message")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a:setOutSideClose(true)
a:setProtagonistInfo(a.data.userInfo)
a:updateFormationInfo(a.data.allHeros)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function updateFormationInfo(a,b)
for c=1,5 do
local d=a.panel:getUIByName(string.format("Image_hero%d",c))
local e=a.panel:getUIByName(string.format("Label_heroName%d",c))
if(b[c])then
local f=HeroIconInfo:new()
f:init(b[c])
local h=BaseHeroIcon:new()
h:setHeroInfo(f,100)
d:addChild(h)
h:refreshPlayerTitle()
e:setText(string.format("%s+%d",h.record.name,b[c].evolve_level))
e:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,b[c].htid))))
else
d:setVisible(false)
e:setVisible(false)
end
end
end
function setProtagonistInfo(a,b)
a:setHeadImage(a.Image_head,b)
a.Label_name:setText(string.format("%s.s%s",b.uname,b.server_id%10000))
a.Label_jingli:setText(b.energy)
local c=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
c:setText(g.util.dealNumToWanStr(b.fight_force))
a.Panel_fighting:addChild(c)
end
function setHeadImage(a,b,c)
local d=HeadIcon:new()
local e={
utid=c.utid,
size=80,
quality=c.quality,
fashionId=c.dress_id,
frameId=c.avatar_id or 0,
title_id=c.title_id or 0
}
d:setData(e)
b:addChild(d)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.superMapFormationInfoPanel end
_B(_M,"dispose",959) end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapGameOverPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"fodderBattle.enterView.cell.SuperMapRewardItemCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.data=c or{}
a._proxy=SuperMapMapProxy:ins()
a:_initData()
a:initLayout()
a:setData()
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_SL_SHENGLIMIANBAN)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell6_fb")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a:setBlackBg(false)
a.Image_bg:setPositionX(a.Image_bg:getPositionX()-g.layerManager.stage_layer_posX)
a.ListView_show=a.panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,70,5,1,70,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"cellCreater",4087)
function setData(a)
a.guildInfo=g.mainData.superMapMapFodderData.guildsData:getSelfGuildInfo()
local b=string.format("%s.s%s",a.guildInfo.GuildName,g.mainData.userdata.server_id%10000)
a.Label_name:setText(b)
a.Label_juntuan_rank:setText(a.data.GuildPoints)
a.Label_geren_num:setText(a.data.PvPKillNum)
a.win=a.data.GuildRank==1
a.Image_fail:setVisible(not a.win)
a.Image_win:setVisible(a.win)
a.data.round=a.data.Round
local c=SuperMapFodderConst.COMPETITIONFB_RESULT_DES[a.data.round]
local d=lang("ui_5216")
if not a.win then
c=SuperMapFodderConst.COMPETITIONFB_RESULT_LOSE_DES[a.data.round]
d=lang("translate_4618")
end
a.Label_mingci:setText(c)
a.Label_if_win:setText(d)
a.Label_mingci:setVisible(a.data.round~=g.superMapFodderConst.COMPETITIONFB.ATK2)
a.Label_if_win:setVisible(a.data.round~=g.superMapFodderConst.COMPETITIONFB.ATK2)
a:updateRewarList()
end
_B(_M,"_initData",5252)
function updateRewarList(a)
local b=SuperMapFodderConst.COMPETITIONFB_RANK[a.data.round]
local c=nil
for d,e in ipairs(a._data)do
if not e.rank[2]and b==e.rank[1]then
c=e.id
break
elseif e.rank[2]and b>=e.rank[1]and b<=e.rank[2]then
c=e.id
break
end
end
local f=a._data[c].win_reward
if c then
if not a.win and b>=2 then
f=a._data[c].fail_reward
end
if b==2 and a.win then
f=a._data[1].win_reward
end
end
a.Panel_reward:setVisible(#f>0)
a._listViewAdapter:resetData(f)
end
function createTabEvent(a)
local b={}
b["Button_8"]=function(...)
a:backScene()
end
return b
end
_B(_M,"backScene",531)
function createTabSound(a)
local b={}
b["Button_8"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function getName(a)return g.panelNameConst.superMapFodderBattleGameOverPanel end
function dispose(a)
a._proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapMapViewPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",2,"ctor",1762,"initLayout",4908,"createTabEvent",2748,"createTabSound",1920)
function getName(a)return g.panelNameConst.superMapFodderBattleMapViewPanel end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapRankPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankCell=_RM"fodderBattle.mapView.cells.SuperMapRankCell"
SuperMapRanklistTabCell=_RM"fodderBattle.mapView.cells.SuperMapRanklistTabCell"
SuperMapRanklistSelfNormalItem=_RM"fodderBattle.mapView.mapComponent.SuperMapRanklistSelfNormalItem"
UIEffectUtil=_RU"UIEffectUtil"
_motion_tags=nil
_selected_index=nil
_panel_myrank_item=nil
_lst_tab_index=nil
_hero_armature=nil
_self_hero_data=nil
_note_head_icon=nil
_have_played_sound=nil
_B(_M,"dispose",7500,"clearData",3975,"ctor",7967,"_dataReady",1555,"addNoter",4754,"removeNoter",3680,"_initLayout",8302,"getButtonListData",6082,"scrollingEvent",103,"_startMotion",4421,"updateContent",6831,"_onSelectTab",1835,"refreshrankTabIndex",2069,"refreshContent",7210,"initSelfInfo",4629,"refreshSelfData",4486,"removeHeroArmature",3191,"updateHeroInfo",8235,"updateSelectIndex",4719,"setHeadImage",7883,"addHeadHandler",1495,"addHeadImage",3775,"removeHeadImage",5955,"_createTabEvent",2599,"_createTabSound",1920)
function getName(a)return g.panelNameConst.superMapFodderBattleRankPanel end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapRanklistInfoPanel",function(...) module(...,_SM"friend.FriendMorePanel",_PS)
_B(_M,"ctor",5626,"dealButton",6804,"run",6997,"collection",6418,"_openFormation",6704,"friendAtk",5799)
function getName(a)return g.panelNameConst.superMapFodderBattleRanklistInfoPanel end end)
_R("game/modules/fodderBattle/mapView/panels/SuperMapRewardViewPanel",function()return function(...) module(...,_SU"BasePanel",_PS)
SuperMapRewardCell=_RM"fodderBattle.enterView.cell.SuperMapRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
local MAX_TAB_NUM=2
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
function ctor(a,b,c)
super.ctor(a)
a._allType=nil
a._cur_type_index=1
a._btnList={}
a.rewardData={}
a:_initData()
a:_initLayout()
a:setOutSideClose(true)
a:setBlackBg()
end
SuperMapRewardViewCell=_RM"fodderBattle.mapView.cells.SuperMapRewardViewCell"
_B(_M,"addNoter",2,"removeNoter",2,"_initData",5252)
function getTypeDataByIndex(a,b)
if a.rewardData[b]then
return a.rewardData[b]
end
local c={}
local d="win_reward"
if b==2 then
d="fail_reward"
end
for e=1,#a._data do
if not g.util:tableIsNil(a._data[e][d])then
c[#c+1]={}
c[#c].record=a._data[e]
c[#c].rewardList=a._data[e][d]
end
end
a.rewardData[b]=c
return a.rewardData[b]
end
function getRewardData(a)
local b={}
for c=1,#a._data do
b[c]={}
b[c].record=a._data[c]
if g.util:tableIsNil(a._data[c]["win_reward"])then
b[c].rewardList=a._data[c]["fail_reward"]
else
b[c].rewardList=a._data[c]["win_reward"]
end
end
return b
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_reward_fb")
a:addWidget(a.panel)
a.panel:addEvent(a:_createEventTab())
local b={}
for c=1,MAX_TAB_NUM do
a["Button_tab"..c]=a.panel:getUIByName("Button_tab"..c)
b[a["Button_tab"..c]]=function()
a:listButtonCallback(c)
end
end
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_tab1)
a.listView_title=a.panel:getUIByName("ListView_rank")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_title,nil,140,1,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a:updateRechargeList()
end
_B(_M,"listButtonCallback",1230)
function updateRechargeList(a)
local b=a:getTypeDataByIndex(a._cur_type_index)
if b then
a._listViewAdapter:resetData(b)
end
end
function cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapRewardCell")
if b~=nil then
return b
end
b=SuperMapRewardCell:new()
b:setCellType("SuperMapRewardCell")
return b
end
_B(_M,"_createEventTab",533,"setCurIndex",554)
function getName(a)return g.panelNameConst.superMapFodderBattleRewardViewPanel end
_B(_M,"dispose",1025) end end,true)
_R("game/modules/fodderBattle/mapView/panels/SuperMapTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTaskCell=_RM"fodderBattle.mapView.cells.SuperMapTaskCell"
_B(_M,"dispose",973)
function ctor(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:initLayout()
a:setOutSideClose(true)
a:setBtnRpState()
a:_addNoter()
end
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP,a.setBtnRpState,a)
end
_B(_M,"_removeNoter",2834)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_task_fb")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Image_personRed=a.panel:getUIByName("Image_personRed")
a.Button_person=a.panel:getUIByName("Button_person")
a.Image_teamRed=a.panel:getUIByName("Image_teamRed")
a.Button_team=a.panel:getUIByName("Button_team")
a.ListView_show=a.panel:getUIByName("ListView_show")
a.Button_all=a.panel:getUIByName("Button_all")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0x65,0x46,0x16),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_person]=function()a:tabsHandler(1)end
b[a.Button_team]=function()a:tabsHandler(2)end
local c={}
c[a.Button_person]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_team]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.Button_person:setTitleOffsetPosition(ccp(0,-10))
a.Button_team:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_person)
a:tabsHandler(1)
local d,e=a:canGetReward()
if d[1]then
a.Image_bg:setTouchEnabled(true)
else
a.Image_bg:setTouchEnabled(false)
end
end
_B(_M,"createTabEvent",2597,"createTabSound",1313)
function getAllTaskReward(a)
local b,c=a:canGetReward()
if not b[1]then return end
local d=function()
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
a:tabsHandler(a.cur_index)
end
a.proxy:recvAllTaskReward(b,d)
end
_B(_M,"canGetReward",7049)
function setBtnRpState(a)
a.Image_personRed:setVisible(g.mainData.superMapFodderTaskData:getSuperMapTaskRpStateByType(1))
a.Image_teamRed:setVisible(g.mainData.superMapFodderTaskData:getSuperMapTaskRpStateByType(2))
a:setAllBtnState()
end
_B(_M,"setAllBtnState",5855,"initList",4839,"_cellBenefitCreater",4098,"tabsHandler",4643,"sortByPriority",7887)
function getName(a)return g.panelNameConst.superMapFodderBattleTaskPanel end end)
