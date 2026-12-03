local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/huntDeer/EnHuntDeerProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3,"essentialData",682)
function enterHuntDeer(a)
local b=g.mainData.userdata.huntdeer_close
local c=g.mainData.huntDeerData._team_id and g.mainData.huntDeerData._team_id>0
if b or not c then
g.alertSuspend:showAlert(lang("translate_1009"))
return
end
if g.mainData.huntDeerData:getNeedReset()then
g.mainData.huntDeerData:resetState()
end
local d=g.mainData.huntDeerData:checkIsInOpenTime()
if d then
g.moduleManager.open(g.sceneNameConst.huntDeerMapScene,nil,true)
else
g.moduleManager.open(g.sceneNameConst.huntDeerEndScene,nil,true)
end
end end)
_R("game/modules/huntDeer/HuntDeerEndRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
rankPath={"jsonUI/publicSource/word/public_word_first.png",
"jsonUI/publicSource/word/public_word_second.png",
"jsonUI/publicSource/word/public_word_third.png"}
_B(_M,"dispose",958,"ctor",775)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_mapEndCell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_name=a._panel:getUIByName("Label_groupName")
a._lb_score=a._panel:getUIByName("Label_groupScore")
a._img_rank=a._panel:getUIByName("Image_RankNum")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_score)
end
_B(_M,"setData",3639)
function updateCell(a)
local b=ccc3(0xff,0xff,0xfe)
if a._data.uname then
local c=string.format(".s%s",a._data.server_id%10000)
a._lb_name:setText(a._data.uname..c)
b=ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality))
else
local d=0
if a._data["group_id"]and string.len(a._data["group_id"])>0 then
local e=string.sub(a._data["group_id"],5,-1)
if string.find(e,"_")then
local f=g.util:split(e,"_")
d=(tonumber(f[1])or 0)+(tonumber(f[2])or 0)
else
d=tonumber(e)
end
end
local h=string.format(".s%s",d%10000)
a._lb_name:setText(a._data.guild_name..h)
end
a._lb_name:setColor(b)
a._lb_score:setText(a._data.score)
local i=rankPath[a._index]
if i then
a._img_rank:loadTexture(i)
end
end end)
_R("game/modules/huntDeer/HuntDeerEndScene",function(...) module(...,_SU"BaseScene",_PS)
HuntDeerProxy=_RM"huntDeer.HuntDeerProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HuntDeerEndRankCell=_RM"huntDeer.HuntDeerEndRankCell"
_proxy=nil
function clear(a)
a:removeCdTimer()
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
if a._legion_list_adapter then
a._legion_list_adapter:dispose()
end
a._legion_list_adapter=nil
a._proxy=nil
end
_B(_M,"removeCdTimer",2562)
function ctor(a,b)super.ctor(a,b)a._proxy=HuntDeerProxy:ins()end
_B(_M,"sceneReady",228)
function enterShow(a,b)
super.enterShow(a)
if a._proxy:getEndRankData()then
a:dataReady()
else
a._proxy:sendGetEndRank(function()
a:dataReady()
end)
end
end
function dataReady(a)
a:initLayout()
a:sceneReady()
a:updateListInfo()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_mapEnd")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_weiming=a._panel:getUIByName("Label_weiwangNum")
a._lb_my_rank=a._panel:getUIByName("Label_personalRankNum")
a._lb_legion_rank=a._panel:getUIByName("Label_groupNum")
a._lb_weiming:setText(g.mainData.userdata:getHuntDeerCoin())
g.util.addLabelStroke(a._lb_weiming)
g.util.addLabelStroke(a._lb_my_rank)
g.util.addLabelStroke(a._lb_legion_rank)
a._lb_time=a._panel:getUIByName("Label_endTime1")
a._lb_time_des=a._panel:getUIByName("Label_endTime")
local b=a._panel:getUIByName("ListView_personalRank")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,HuntDeerEndRankCell,85)
b=a._panel:getUIByName("ListView_groupRank")
a._legion_list_adapter=ListViewWithBaseCellAdapter:new()
a._legion_list_adapter:regUI(b,HuntDeerEndRankCell,85)
a:initCdTimer()
end
function initCdTimer(a)
local b=a._proxy:checkCurIsOpen()
local c=0
local d=""
if b then
c=a._proxy:getEndTime()
d=lang("ui_2657")
else
c=a._proxy:getOpenTime()
d=lang("ui_2683")
end
a._lb_time_des:setText(d)
a._lb_time:setPositionX(a._lb_time_des:getPositionX()+a._lb_time_des:getContentSize().width)
local e=g.timeManager:getServerTime()
local f=c-e
if f>0 then
a._left_cd_time=f
local h=function()
a._left_cd_time=a._left_cd_time-1
local b=g.timeUtil:getTimeStringLongTime(a._left_cd_time,true)
a._lb_time:setText(b)
end
local i=function()
a:removeCdTimer()
a:initCdTimer()
end
a._cd_timer=g.timerManager:addTimer(1,h,i,a._left_cd_time)
local j=g.timeUtil:getTimeStringLongTime(a._left_cd_time,true)
a._lb_time:setText(j)
end
end
function updateListInfo(a)
local b=a._proxy:getEndRankData()
local c=b["user_self_rank"]or 0
a._lb_my_rank:setText(c)
local d=b["guild_self_rank"]or 0
a._lb_legion_rank:setText(d)
local e=b["user_top"]or{}
a._list_adapter:resetData(e)
local f=b["guild_top"]or{}
a._legion_list_adapter:resetData(f)
end
_B(_M,"closeHandler",531)
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:closeHandler()end
b["Button_intro"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,44)end
b["Button_ranklist"]=function()g.moduleManager.open(g.panelNameConst.huntDeerRankPanel)end
b["Button_shop"]=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_GEM)end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_intro"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_ranklist"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shop"]=g.soundConst.SOUND_SHOP
return b
end
_B(_M,"backScene",220) end)
_R("game/modules/huntDeer/HuntDeerMapScene",function(...) module(...,_SU"BaseScene",_PS)
HuntDeerProxy=_RM"huntDeer.HuntDeerProxy"
TouchSprite=_RU"touchSprite.TouchSprite"
HuntDeerMap=_RM"huntDeer.map.HuntDeerMap"
ScrollViewAdapter=_RU"ScrollViewAdapter"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
ChatConst=_RC"ChatConst"
MAP_SCALE_MAX=1
MAP_SCALE_MIN=0.55
MAP_SCALE_NORMAL=0.75
_proxy=nil
function clear(a)
g.assetManager:removeSpriteFrameByName("huntDeer")
g.assetManager:removeSpriteFrameByName("mine")
a:removeCdTimer()
a:removeStopTimer()
if a._soundBg then
AudioEngine.stopEffect(a._soundBg)
end
a._soundBg=nil
if a._scroll_apaper then
a._scroll_apaper:dispose()
end
a._scroll_apaper=nil
if a._clickEventControllerLayer then
a._clickEventControllerLayer:unregisterScriptTouchHandler()
end
a._clickEventControllerLayer=nil
if a._mainScene then
a._mainScene:dispose()
end
a._mainScene=nil
a:removeCdTimer()
a:unloadEffect()
a:removeBindable()
a:_removeNoter()
a._proxy=nil
if a._lb_rich_des then
a._lb_rich_des:removeFromParentAndCleanup(true)
end
a._lb_rich_des=nil
end
function _removeNoter(a)
removeNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE,a)
removeNotification(g.noteConst.NOTE_HUNTDEER_QUICK_TRACE,a)
removeNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY,a)
removeNotification(g.noteConst.NOTE_HUNTDEER_REFRESH_STOP,a)
end
function _addNoter(a)
regNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE,a.updateRed,a)
regNotification(g.noteConst.NOTE_HUNTDEER_QUICK_TRACE,a.locateTraceCity,a)
regNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY,a.updateBaseInfo,a)
regNotification(g.noteConst.NOTE_HUNTDEER_REFRESH_STOP,a.updateRed,a)
end
function removeBindable(a)
g.mainData.userdata:unbindSetter("huntdeer_coin",a)
g.mainData.huntDeerData:unbindSetter("_my_score",a)
g.mainData.huntDeerData:unbindSetter("_trace_times_change",a)
g.mainData.huntDeerData:unbindSetter("_fight_num_change",a)
end
function addBindable(a)
g.mainData.userdata:bindSetter("huntdeer_coin",a.updateResource,a)
g.mainData.huntDeerData:bindSetter("huntdeer_coin",a.updateResource,a)
g.mainData.huntDeerData:bindSetter("_trace_times_change",a.updateRed,a)
g.mainData.huntDeerData:bindSetter("_fight_num_change",a.updateRed,a)
end
function loadEffect(a)
g.assetManager:loadRes("copy/fubenjian")
g.assetManager:loadRes("common/chengchijiemianTX_jihuo")
g.assetManager:loadRes("common/chengchijiemianTX_wodeweizhi_down")
g.assetManager:loadRes("common/chengchijiemianTX_wodeweizhi_up")
g.assetManager:loadRes("common/chengchijiemianTX_xuanshang")
g.assetManager:loadRes("common/chengchiTX_hong_down")
g.assetManager:loadRes("common/chengchiTX_hong_up")
g.assetManager:loadRes("common/chengchiTX_cheng_down")
g.assetManager:loadRes("common/chengchiTX_cheng_up")
g.assetManager:loadRes("common/chengchiTX_zi_down")
g.assetManager:loadRes("common/chengchiTX_zi_up")
g.assetManager:loadRes("common/chengchiTX_lan_down")
g.assetManager:loadRes("common/chengchiTX_lan_up")
g.assetManager:loadRes("common/chengchiTX_lv_down")
g.assetManager:loadRes("common/chengchiTX_lv_up")
g.assetManager:loadRes("common/chengchijiemianTX_zhuijiling")
g.assetManager:loadRes("common/chengchijiemianTX_chengwaizhuijiling")
end
function unloadEffect(a)
g.assetManager:removeRes("copy/fubenjian")
g.assetManager:removeRes("common/chengchijiemianTX_jihuo")
g.assetManager:removeRes("common/chengchijiemianTX_wodeweizhi_down")
g.assetManager:removeRes("common/chengchijiemianTX_wodeweizhi_up")
g.assetManager:removeRes("common/chengchijiemianTX_xuanshang")
g.assetManager:removeRes("common/chengchiTX_hong_down")
g.assetManager:removeRes("common/chengchiTX_hong_up")
g.assetManager:removeRes("common/chengchiTX_cheng_down")
g.assetManager:removeRes("common/chengchiTX_cheng_up")
g.assetManager:removeRes("common/chengchiTX_zi_down")
g.assetManager:removeRes("common/chengchiTX_zi_up")
g.assetManager:removeRes("common/chengchiTX_lan_down")
g.assetManager:removeRes("common/chengchiTX_lan_up")
g.assetManager:removeRes("common/chengchiTX_lv_down")
g.assetManager:removeRes("common/chengchiTX_lv_up")
g.assetManager:removeRes("common/chengchijiemianTX_zhuijiling")
g.assetManager:removeRes("common/chengchijiemianTX_chengwaizhuijiling")
end
_B(_M,"removeCdTimer",2562,"removeStopTimer",2566,"clearMainScene",4260)
function ctor(a,b)
super.ctor(a,b)
a._proxy=HuntDeerProxy:ins()
g.assetManager:addSpriteFrameByName("huntDeer")
g.assetManager:addSpriteFrameByName("mine")
end
function sceneReady(a)
super.sceneReady(a)
if a._soundBg==nil then
end
end
_B(_M,"enterShow",2988)
function dataReady(a)
local b=g.timeManager:getServerTime()
g.mainData.huntDeerData:setIsOpenTag(b)
a:loadEffect()
a:initLayer()
a:initLayout()
a:addBindable()
a:_addNoter()
a:sceneReady()
a:updateLayer()
end
function initLayer(a)
a:clearMainScene()
a._main_layer=CCScrollView:create()
a._main_layer:setBounceable(false)
a:addChild(a._main_layer,1)
local b=a:getTouchPriority()
a._main_layer:setTouchPriority(b-1)
g.util:adapterNodePosition(a._main_layer,false)
a:initBlankLayer()
a._touch_layer=CCLayer:create()
a:addChild(a._touch_layer,3)
SpriteTouchEvent.setTouchLayer(a._touch_layer,b-3)
a._ui_layer=TouchGroup:create()
a:addChild(a._ui_layer,4)
a._ui_layer:setTouchPriority(b-4)
a._mainScene=HuntDeerMap:new()
local c=g.config.designSize
local d=c.width
local e=0
if(g.layerManager.is_need_selfAdaptation_bg)then
d=c.width*g.layerManager.selfAdaptation_scaleX
e=(c.width-d)/2
end
a._main_layer:setViewSize(CCSize(d,c.height))
a._main_layer:setPositionX(e)
a._main_layer:setContainer(a._mainScene)
a._main_layer:setBounceable(false)
a._main_layer:setMinAndMaxScale(MAP_SCALE_MIN,MAP_SCALE_MAX)
a._main_layer:setZoomScale(MAP_SCALE_MIN)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_map")
a._panel:setTouchEnabled(false)
a._ui_layer:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_resource=a._panel:getUIByName("Label_weiwangNum")
a._lb_score=a._panel:getUIByName("Label_jifenNum")
a._lb_guild_score=a._panel:getUIByName("Label_juntuanNum")
a._lb_time=a._panel:getUIByName("Label_endTime")
a._lb_city=a._panel:getUIByName("Label_cityName")
a._lb_time_des=a._panel:getUIByName("Label_end")
a._lb_stop=a._panel:getUIByName("Label_stop")
a._lb_stop_time_des=a._panel:getUIByName("Label_stopTime")
a._lb_stop_time=a._panel:getUIByName("Label_stopTime1")
g.util.addLabelStroke(a._lb_resource)
g.util.addLabelStroke(a._lb_score)
g.util.addLabelStroke(a._lb_guild_score)
g.util.addLabelStroke(a._lb_time)
g.util.addLabelStroke(a._lb_city)
g.util.addLabelStroke(a._lb_stop)
g.util.addLabelStroke(a._lb_stop_time_des)
g.util.addLabelStroke(a._lb_stop_time)
a._img_task_red=a._panel:getUIByName("Image_red")
a._img_trace_red=a._panel:getUIByName("Image_red1")
a._panel_hide=a._panel:getUIByName("Panel_hide")
a._panel_bottom=a._panel:getUIByName("Panel_bottom")
a._btn_set=a._panel:getUIByName("Button_fight")
a._btn_sure=a._panel:getUIByName("Button_confirm")
a._panel_top_button=a._panel:getUIByName("Panel_smallTop")
a._btn_sure:setVisible(false)
a:toMyPostionHandler(false)
a:initCdTimer()
a:initStopTimer()
end
function initCdTimer(a)
local b=a._proxy:checkCurIsOpen()
local c=0
local d=""
if b then
c=a._proxy:getEndTime()
d=lang("ui_2657")
else
c=a._proxy:getOpenTime()
d=lang("translate_1677")
end
a._lb_time_des:setText(d)
a._lb_time:setPositionX(a._lb_time_des:getPositionX()+a._lb_time_des:getContentSize().width)
local e=g.timeManager:getServerTime()
local f=c-e
if f>0 then
a._left_cd_time=f
local h=function()
a._left_cd_time=a._left_cd_time-1
local b=g.timeUtil:getTimeStringLongTime(a._left_cd_time,true)
a._lb_time:setText(b)
end
local i=function()
a:removeCdTimer()
a:initCdTimer()
local b=a._proxy:checkCurIsOpen()
if not b then
local c=g.moduleManager:getCurrentSceneName()
if c==g.sceneNameConst.huntDeerMapScene then
a._proxy:sendLeave()
g.moduleManager.backScene()
g.moduleManager.open(g.sceneNameConst.huntDeerEndScene,nil,true)
end
end
end
a._cd_timer=g.timerManager:addTimer(1,h,i,a._left_cd_time)
local j=g.timeUtil:getTimeStringLongTime(a._left_cd_time,true)
a._lb_time:setText(j)
end
end
function initStopTimer(a)
local b=g.databaseManager.huntDeerCityReader:getAllIds()
if not a._proxy:checkNeedStopTime(b[1])then
a._lb_stop:setVisible(false)
return
end
local c=g.timeManager:getServerTime()
local d=g.databaseManager.huntDeerConfigReader:getOpenDayStopTime()
a._left_stop_time=0
if d[1]and d[2]then
local e=false
local f=function()
a._left_stop_time=a._left_stop_time-1
if e then
local b=g.timeUtil:getTimeString(a._left_stop_time)
a._lb_stop_time:setText(b)
end
end
local h=function()
a:removeStopTimer()
a:initStopTimer()
end
if d[1]>c then
a._left_stop_time=d[1]-c
elseif d[2]>c then
a._left_stop_time=d[2]-c
e=true
end
if a._left_stop_time>0 then
a._stop_timer=g.timerManager:addTimer(1,f,h,a._left_stop_time)
if e then
local i=g.timeUtil:getTimeString(a._left_stop_time)
a._lb_stop_time:setText(i)
end
end
a._lb_stop:setVisible(e)
else
a._lb_stop:setVisible(false)
end
end
function updateLayer(a)
a:updateBaseInfo()
a:updateResource()
a:updateRed()
end
function updateResource(a)
a._lb_resource:setText(g.mainData.userdata:getHuntDeerCoin())
a._lb_score:setText(a._proxy:getMyScore())
end
function updateBaseInfo(a)
a._lb_score:setText(a._proxy:getMyScore())
a._lb_guild_score:setText(a._proxy:getMyLegionScore())
a._lb_city:setText(lang("ui_2017"))
if a._lb_rich_des then
a._lb_rich_des:removeFromParentAndCleanup(true)
end
a._lb_rich_des=nil
local b=a._proxy:getMyLegionCitys()
if b then
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.huntDeerCityReader:getRowById(d)
local h=ccc3(g.qualityColourConst.getColourByQualityId(f["quality"]))
local i=f["city_name"].." "
local j={["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=i,["color"]=h,
["fontSize"]=22,["isStroke"]=false}
table.insert(c,j)
end
a._lb_rich_des=g.richTextUtil:createRichTextFromTable(c,CCSize(160,70))
a._lb_rich_des:setAnchorPoint(ccp(0,1))
a._lb_rich_des:setPosition(ccp(145,443))
a._panel_hide:addChild(a._lb_rich_des,1)
if#c>0 then
a._lb_city:setText("")
end
end
end
function convergeStatusChange(a,b)
if b then
a._proxy:setIsSetConverge(true)
a._panel_hide:setVisible(false)
a._panel_top_button:setVisible(false)
a._panel_bottom:setVisible(false)
a._btn_sure:setVisible(true)
a._btn_set:setVisible(false)
else
a._proxy:setIsSetConverge(false)
a._panel_hide:setVisible(true)
a._panel_top_button:setVisible(true)
a._panel_bottom:setVisible(true)
a._btn_sure:setVisible(false)
a._btn_set:setVisible(true)
end
sendNotification(g.noteConst.NOTE_HUNTDEER_CONVERGE_STATUS)
end
_B(_M,"updateRed",4286)
function setConvergeHandler(a)
if a._proxy:checkCanSetConverge()then
a:convergeStatusChange(true)
else
local b=a._proxy:getConvergeCityId()
if b and b>0 then
local c,d=a:getPosByCityId(b)
a:setContentPos(c,d,true)
else
g.alertSuspend:showAlert(lang("translate_1678"))
end
end
end
function sureConvergetHandler(a)
a._proxy:sendSetConverge(function()
a:convergeStatusChange(false)
end)
end
function toMyPostionHandler(a,b,c)
local d=a._proxy:getMyCityId()
if d and d>0 then
local e,f=a:getPosByCityId(d)
a:setContentPos(e,f,b)
else
if c then
g.alertSuspend:showAlert(lang("translate_1657"))
end
end
end
function closeHandler(a)
if a._proxy:getIsSetConverge()then
a:convergeStatusChange(false)
else
a._proxy:sendLeave()
g.moduleManager.backScene()
end
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:closeHandler()end
b["Button_intro"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,44)end
b["Button_task"]=function()g.moduleManager.open(g.panelNameConst.huntDeerTaskPanel)end
b["Button_ranklist"]=function()g.moduleManager.open(g.panelNameConst.huntDeerRankPanel)end
b["Button_shop"]=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_GEM)end
b["Button_zhuijiling"]=function()g.moduleManager.open(g.panelNameConst.huntDeerTracePanel)end
b["Button_chat"]=function()g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_GUILD})end
b["Button_zhanji"]=function()g.moduleManager.open(g.panelNameConst.huntDeerReportPanel)end
b["Button_myPosition"]=function()a:toMyPostionHandler(true,true)end
b["Button_fight"]=function()a:setConvergeHandler()end
b["Button_confirm"]=function()a:sureConvergetHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_intro"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_task"]=g.soundConst.SOUND_TASK
b["Button_ranklist"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shop"]=g.soundConst.SOUND_SHOP
b["Button_zhuijiling"]=g.soundConst.SOUND_SHOP
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_myPosition"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backScene(a)
super.backScene(a)
if a._soundBg==nil then
end
local b=a._proxy:checkCurIsOpen()
if b then
a._main_layer:setTouchEnabled(true)
a._touch_layer:setTouchEnabled(true)
a._ui_layer:setTouchEnabled(true)
a._clickEventControllerLayer:setTouchEnabled(true)
a:updateLayer()
if a._mainScene then
a._mainScene:updateMapCell()
end
else
a._proxy:sendLeave()
g.moduleManager.backScene()
g.moduleManager.open(g.sceneNameConst.huntDeerEndScene,nil,true)
end
end
function hideScene(a)
super.hideScene(a)
if a._soundBg then
AudioEngine.stopEffect(a._soundBg)
end
a._soundBg=nil
a._main_layer:setTouchEnabled(false)
a._touch_layer:setTouchEnabled(false)
a._ui_layer:setTouchEnabled(false)
a._clickEventControllerLayer:setTouchEnabled(false)
end
function initBlankLayer(a)
a._clickEventControllerLayer=CCLayer:create()
a:addChild(a._clickEventControllerLayer,2)
a._clickEventControllerLayer:setTouchEnabled(true)
a._clickEventControllerLayer:setContentSize(g.config.designSize)
local b=a:getTouchPriority()-2
a._touchPointsMap={}
local function c(b,c)
local d=a._main_layer:getContainer()
if b=="began"then
return true
elseif b=="moved"then
for e=1,#c/3 do
a._touchPointsMap[c[e*3]]={c[e*3-2],c[e*3-1]}
end
if a:getMapNum(a._touchPointsMap)==2 then
a._main_layer:setTouchEnabled(false)
a._touch_layer:setTouchEnabled(false)
if not(a._touchPointsMap[0]and a._touchPointsMap[1])then
return
end
local f,g,h,i=a._touchPointsMap[0][1],a._touchPointsMap[0][2],a._touchPointsMap[1][1],a._touchPointsMap[1][2]
_global_layer_p1=d:convertToNodeSpace(ccp(f,g))
_global_layer_p2=d:convertToNodeSpace(ccp(h,i))
_global_mlayer_p1=a._main_layer:convertToNodeSpace(ccp(f,g))
_global_mlayer_p2=a._main_layer:convertToNodeSpace(ccp(h,i))
if not a.firsttouch then
a.firsttouch=true
a.distance=ccpDistance(_global_layer_p1,_global_layer_p2)
end
local j=ccpMidpoint(_global_mlayer_p1,_global_mlayer_p2)
local k=ccpDistance(_global_layer_p1,_global_layer_p2)
a:setZoomScale(d:getScale()*k/a.distance,j)
elseif a:getMapNum(a._touchPointsMap)==1 then
if a._touchPointsMap[0]then
if not a._oneTouch then
a._oneTouch=true
a._oldp=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])
end
local l=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])
if ccpDistance(l,a._oldp)>20 then
a._touch_layer:setTouchEnabled(false)
end
else
a._touch_layer:setTouchEnabled(false)
end
end
elseif b=="ended"then
for m=1,#c/3 do
if a._touchPointsMap[c[m*3]]then
if c[m*3]==0 or c[m*3]==1 then
a.firsttouch=false
a.distance=0
end
a._touchPointsMap[c[m*3]]=nil
end
end
if next(a._touchPointsMap)==nil then
a._main_layer:setTouchEnabled(true)
a._touch_layer:setTouchEnabled(true)
a.firsttouch=false
a.distance=0
a._oldp=nil
a._oneTouch=false
end
end
end
a._clickEventControllerLayer:registerScriptTouchHandler(c,true,b,false)
a._clickEventControllerLayer:setTouchPriority(b)
end
_B(_M,"getMapNum",3631)
function setZoomScale(a,b,c)
local d,e=MAP_SCALE_MIN,MAP_SCALE_MAX
local f=a._main_layer:getContainer()
if not(f:getScale()==b)then
local g,h,i
i=c
g=f:convertToNodeSpace(i)
if b>=d and b<=e then
f:setScale(b)
end
h=f:convertToWorldSpace(g);
local j=ccpSub(i,h);
local k=ccpAdd(ccp(f:getPositionX(),f:getPositionY()),j)
a._main_layer:setContentOffset(ccpAdd(ccp(f:getPositionX(),f:getPositionY()),j))
end
end
function setContentPos(a,b,c,d)
local e=a._main_layer:getContainer():getScale()
local f=g.config.designSize
local h=ccp(f.width/2-b*e,f.height/2-c*e)
if d then
local i=a._main_layer:minContainerOffset()
local j=a._main_layer:maxContainerOffset()
h.x=math.max(i.x,math.min(j.x,h.x))
h.y=math.max(i.y,math.min(j.y,h.y))
a._main_layer:setContentOffsetInDuration(h,0.3)
else
a._main_layer:setContentOffset(h)
end
end
function getPosByCityId(a,b)
local c=g.databaseManager.huntDeerCityReader:getRowById(b)
return c["loaction"][1],c["loaction"][2]
end
function locateTraceCity(a)
local b=a._proxy:getTraceCityId()
if b then
local c,d=a:getPosByCityId(b)
a:setContentPos(c,d,true)
end
end end)
_R("game/modules/huntDeer/HuntDeerProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
_end_rank_data=nil
_is_set_converge=nil
_select_converge_city=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_HUNTDEER_ENTER_HALL end
_B(_M,"essentialData",682)
function parseData(a,b)g.mainData.huntDeerData:initOccupyInfo(b)end
_B(_M,"checkCurIsOpen",898,"getEndTime",902)
function getOpenTime(a)return g.mainData.huntDeerData:getNextWeekOpenTime()end
_B(_M,"checkNeedStopTime",1373,"getOccupyItemByCityId",1374,"getConvergeCityId",899,"getTraceCityId",903,"getTraceCityPosition",904)
function getShowCityList(a)return g.databaseManager.huntDeerCityReader:getAllCityDtos()end
_B(_M,"getMyCityId",900)
function getMyScore(a)return g.mainData.huntDeerData:getMyScore()end
function getMyLegionCitys(a)return g.mainData.huntDeerData:getMyLegionCitys()end
_B(_M,"getMyLegionScore",901)
function getEndRankData(a)return a._end_rank_data end
_B(_M,"getTaskRed",907,"getTraceRed",906)
function setIsSetConverge(a,b)
a._is_set_converge=b
if b then
a._select_converge_city=a:getConvergeCityId()
end
end
function getIsSetConverge(a)return a._is_set_converge end
function setSelectConvergeCity(a,b)a._select_converge_city=b end
function getSelectConvergeCity(a)return a._select_converge_city end
function sendGetEndRank(a,b)
g.network:sendMsg(g.netConst.CS_HUNTDEER_GET_ENDRANK,function(c,d)
a._end_rank_data=c
if b then
b()
end
end,{})
end
function checkIsAttackCity(a,b)
local c=false
local d=a:getMyCityId()
if not d or d<=0 then
return
end
if d==b then
c=true
end
local e=g.databaseManager.huntDeerCityReader:getRowById(d)
if e["link_city_id"]then
for f,h in pairs(e["link_city_id"])do
if b==h then
c=true
break
end
end
end
return c
end
function checkCanSetConverge(a,b)
local c=g.mainData.legionData:getGuildID()
if not c then
if b then
g.alertSuspend:showAlert(lang("translate_1655"))
end
return false
end
local d=g.mainData.legionData:getGuildMemberType()
if d==g.legionConst.LEADER then
return true
else
if b then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
end
return false
end
end
function sendSetConverge(a,b)
if not a:checkCanSetConverge(true)then
return
end
if a._select_converge_city==a:getConvergeCityId()then
if b then
b()
end
return
end
g.network:sendMsg(g.netConst.CS_HUNTDEER_SET_CONVERGE,function(c,d)
a._is_set_converge=false
local e=a:getConvergeCityId()
g.mainData.huntDeerData:setConvergeCityId(a._select_converge_city)
a._select_converge_city=nil
g.alertSuspend:showAlert(lang("legion_set_success"))
sendNotification(g.noteConst.NOTE_HUNTDEER_SET_CONVERGE,{lst_id=e})
if b then
b()
end
end,{a._select_converge_city or 0})
end
function sendLeave(a)
g.network:sendMsg(g.netConst.CS_HUNTDEER_LEAVE_HALL,function(a,b)
end,{})
end end)
_R("game/modules/huntDeer/HuntDeerRedManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil _red_states=nil
_B(_M,"ins",951,"dispose",2,"ctor",2)
function updateRedState(a,b)
local c=false
local d=g.mainData.huntDeerData:checkIsInOpenTime()
if d then
local e=g.mainData.huntDeerTaskData:checkHasTaskReward()
local f=g.mainData.huntDeerData:getTraceTimesRed()
c=e or f
if c==nil then
c=false
end
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,
{key=g.menuConst.MAIN_MENU_HUNTDEER,isShow=c,isAct=true,isOpen=d})
end end)
_R("game/modules/huntDeer/city/HuntDeerCityLegionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_B(_M,"dispose",954,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_cityBelongRankCell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_rank=a._panel:getUIByName("Label_rankNum")
a._lb_legion=a._panel:getUIByName("Label_groupName")
a._lb_score=a._panel:getUIByName("Label_groupScore")
g.util.addLabelStroke(a._lb_rank,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_legion,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_score,ccc3(0,0,0))
end
_B(_M,"setData",3636)
function updateCell(a)
a._lb_rank:setText(string.format(lang("armRecuit_5"),a._index))
a._lb_score:setText(string.format(lang("translate_1668"),a._data["occupy_num"]))
local b=0
if a._data["group_id"]and string.len(a._data["group_id"])>0 then
local c=string.sub(a._data["group_id"],5,-1)
if string.find(c,"_")then
local d=g.util:split(c,"_")
b=(tonumber(d[1])or 0)+(tonumber(d[2])or 0)
else
b=tonumber(c)
end
end
if b>0 then
local e=string.format(".s%s",b%10000)
a._lb_legion:setText(a._data["guild_name"]..e)
else
a._lb_legion:setText(a._data["guild_name"])
end
end end)
_R("game/modules/huntDeer/city/HuntDeerCityLinkCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
HuntDeerCityProxy=_RM"huntDeer.city.HuntDeerCityProxy"
_data=nil
_B(_M,"dispose",1634)
function ctor(a)
super.ctor(a)
a._proxy=HuntDeerCityProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_linkCityCell")
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a._panel)
a._lb_city=a._panel:getUIByName("Label_cityName")
g.util.addLabelStroke(a._lb_city,ccc3(0,0,0))
a._img_city=a._panel:getUIByName("Image_city")
a._img_nameBg=a._panel:getUIByName("Image_quality")
end
_B(_M,"setData",3636)
function updateCell(a)
if not a._data then
return
end
local b=CCSize(90,68)
local c=a._data["city"]
a._lb_city:setText(c["city_name"])
local d=string.format("jsonUI/uiSource/huntDeer/%s.png",c.pic_big)
a._img_city:loadTexture(d)
a._img_city:ignoreContentAdaptWithSize(false)
a._img_city:setSize(b)
local e=string.format("jsonUI/uiSource/huntDeer/%s.png",c.quality)
a._img_nameBg:loadTexture(e)
a._lb_city:setPositionY(0)
a._img_nameBg:setPositionY(20)
a._lb_city:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))
if a._trace_tag_img then
a._trace_tag_img:removeFromParentAndCleanup(true)
a._trace_tag_img=nil
end
if a._converge_tag_img then
a._converge_tag_img:removeFromParentAndCleanup(true)
a._converge_tag_img=nil
end
local f=false
local h=a._data["near_trace"]
local i=nil
if h then
f=h[c.id]
i="public_icon_zhuijiling.png"
end
if a._data["show_trace"]then
local j=a._proxy:getTraceCityId()
if j and j==c.id then
f=true
i="public_icon_zhuijiling1.png"
end
end
if f then
a._trace_tag_img=ImageView:create()
a._trace_tag_img:loadTexture(g.resPathConst.PublicSourceIcon..i)
a._trace_tag_img:setPosition(ccp(20,65))
a._panel:addChild(a._trace_tag_img)
end
local k=false
local l=a._data["near_converge"]
local m=nil
if l then
k=l[c.id]
m="public_icon_jihuoda.png"
end
if a._data["show_converge"]then
local n=a._proxy:getConvergeCityId()
if n and n==c.id then
k=true
m="public_icon_jihuoda1.png"
end
end
if k then
a._converge_tag_img=ImageView:create()
a._converge_tag_img:loadTexture(g.resPathConst.PublicSourceIcon..m)
a._converge_tag_img:setPosition(ccp(100,65))
a._panel:addChild(a._converge_tag_img)
end
end
function cityHandler(a)
local b=a._data["city"]
sendNotification(g.noteConst.NOTE_HUNTDEER_LINK_CITY,b.id)
end
function createTabEvent(a)
local b={}
b["Image_city"]=function()a:cityHandler()end
return b
end
function createTabSound(a)
local b={}
b["Image_city"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/huntDeer/city/HuntDeerCityLinkTip",function(...) module(...,_SU"BasePanel",_PS)
HuntDeerCityProxy=_RM"huntDeer.city.HuntDeerCityProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HuntDeerCityLinkCell=_RM"huntDeer.city.HuntDeerCityLinkCell"
_proxy=nil
function dispose(a)
a._proxy=nil
a._city_id=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=HuntDeerCityProxy:ins()
a._city_id=c
a:initLayout()
a:updateLayout()
a._panel:setScale(0.3)
a._panel:runAction(CCScaleTo:create(0.1,1))
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_arenaLinkCity")
a:addWidget(a._panel)
a:setOutSideClose(true,true,true)
local b=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,HuntDeerCityLinkCell,120,5)
a._panel:setAnchorPoint(ccp(0,0))
a._panel:setPosition(ccp(700,50))
end
function updateLayout(a)
local b=a._proxy:getMyCityId()
local c=(b==a._city_id)
local d=nil
local e=nil
local f=nil
local h=nil
if c then
d=a._proxy:getCloserToTraceCity(a._city_id)
e=a._proxy:getCloserToConvergeCity(a._city_id)
f=true
h=true
end
local i=g.databaseManager.huntDeerCityReader:getRowById(a._city_id)
local j=i["link_city_id"]
local k={}
for l,m in pairs(j)do
local n=g.databaseManager.huntDeerCityReader:getRowById(m)
local o={}
o["city"]=n
o["near_trace"]=d
o["near_converge"]=e
o["show_trace"]=f
o["show_converge"]=h
table.insert(k,o)
end
a._list_adapter:resetData(k)
end
_B(_M,"clickOutSideHandler",1533)
function getName(a)return g.panelNameConst.huntDeerCityLinkTip end end)
_R("game/modules/huntDeer/city/HuntDeerCityPageItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HuntDeerCityProxy=_RM"huntDeer.city.HuntDeerCityProxy"
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSizeMake(70,70))
a:setTouchEnabled(true)
a._proxy=HuntDeerCityProxy:ins()
a._panel=g.baseJsonUI:new("UI_huntDeer_arenaPageIcon")
a:addChild(a._panel)
a._img_bg=a._panel:getUIByName("Image_bg")
a._lb_page=a._panel:getUIByName("Label_page")
a._panel:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
a._proxy:jumpToPage(a.index)
a:cellSelectedBySelf()
end
end)
end
function setData(a,b,c)
super.setData(a,b)
a.index=c
a._lb_page:setText(tostring(c))
end
function setSelected(a)
super.setSelected(a)
a._img_bg:loadTexture(string.format("%smine/mine_barItem2.png",g.resPathConst.UiSource))
a._lb_page:setColor(ccc3(0xff,0xff,0xff))
end
function cancelSelected(a)
super.cancelSelected(a)
a._img_bg:loadTexture(string.format("%smine/mine_barItem1.png",g.resPathConst.UiSource))
a._lb_page:setColor(ccc3(0xec,0xd7,0xb7))
end end)
_R("game/modules/huntDeer/city/HuntDeerCityPointItem",function(...) module(...,_SU"BaseUI",_PS)
HuntDeerCityProxy=_RM"huntDeer.city.HuntDeerCityProxy"
HeroConst=_RC"HeroConst"
_proxy=nil
_info=nil
_enemy_info=nil
function dispose(a)
a._proxy=nil
a._info=nil
a._enemy_info=nil
a:removeHeroSprite()
super.dispose(a)
end
_B(_M,"removeHeroSprite",3190)
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=HuntDeerCityProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_arenaPlayer")
a._con_size=a._panel:getSize()
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_tag=a._panel:getUIByName("Image_inforBg")
a._lb_name=a._panel:getUIByName("Label_playerName")
a._lb_fight=a._panel:getUIByName("Label_fight")
a._lb_legion=a._panel:getUIByName("Label_group")
a._lb_score=a._panel:getUIByName("Label_positionScore")
a._lb_pos=a._panel:getUIByName("Label_positionNum")
a._panel_effect=a._panel:getUIByName("Panel_texiao")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_fight,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_legion,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_score,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_pos,ccc3(0,0,0))
a._panel_touch=a._panel:getUIByName("Panel_click")
a._panel_touch:addTouchEventListener(function(b,c)a:clickHandler(b,c)end)
end
_B(_M,"setData",1232)
function updateLayout(a)
if not a._data then
return
end
a._lb_score:setText(string.format(lang("translate_1666"),a._data["dbItem"]["position_degree"]))
local b=a._data["info"]
a._is_my=b.isMy
local c=nil
local d=1
local e=string.format("%s%s",g.resPathConst.PublicSourceIcon,"public_icon_qizitaren.png")
local f=1
if a._data["is_user"]then
a._lb_name:setText(b["name"]..b["serverName"])
d=b["quality"]or 1
c=a:getMotionId(b)
a._lb_fight:setText(string.format("%s",b["fight_force"]))
a._lb_legion:setText(b["guild_name"])
if b.isMy then
e=string.format("%s%s",g.resPathConst.PublicSourceIcon,"public_icon_qizibenren.png")
end
f=0.75
else
a._lb_name:setText(b["name"])
a._lb_legion:setText("")
a._lb_fight:setText(string.format("%s",b["fight_force"]))
local h=b["hero_id"]
if HeroConst.isHero(h)then
local i=g.databaseManager.heroReader:getInfoById(h)
d=i["init_quality"]
c=i["motion_id"]
else
local j=g.databaseManager.monsterReader:getRowById(h)
local k=j["prototype_id"]
local l=g.databaseManager.monsterTmplReader:getRowById(k)
c=l["motion_id"]
d=l["quality"]or 1
end
end
a._enemy_info={}
a._enemy_info["name"]=b["name"]
a._enemy_info["quality"]=d
a._enemy_info["fc"]=b["fight_force"]
a._enemy_info["server_id"]=b["server_id"]or 0
a._enemy_info["pid"]=b["pid"]or 0
a._img_tag:loadTexture(e)
local m=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setColor(m)
a:removeHeroSprite()
if c then
local n=a._panel:getUIByName("Panel_location")
local o={type=g.modelConst.MT_NPC,motion_id=c,npcData={}}
a._hero_sprite=g.actionDisplayManager:getActionSprite(o)
a._hero_sprite:setScale(f)
n:addNode(a._hero_sprite)
end
a._lb_pos:setText(string.format(lang("translate_1667"),a._data["pos"]))
a:updateTraceArmature()
end
function updateTraceArmature(a)
if a._trace_top_armature then
a._trace_top_armature:removeFromParentAndCleanup(true)
end
a._trace_top_armature=nil
local b=a._proxy:getTraceCityId()
local c=a._proxy:getTraceCityPosition()
if not b or not c then
return
end
local d=nil
if c==a._data["pos"]and b==a._proxy:getCityId()then
local e=a._proxy:getTraceEnemy()
if a._data["is_user"]then
local f=a._data["info"]
if e and e["pid"]==f["pid"]and e["server_id"]==f["server_id"]then
d=true
end
end
end
if d then
local g=CCArmature:create("chengchijiemianTX_chengwaizhuijiling")
local h=g:getAnimation()
h:play("chengchijiemianTX_chengwaizhuijiling",-1,-1,1)
a._trace_top_armature=g
a._trace_top_armature:setPosition(ccp(0,-50))
a._panel_effect:addNode(a._trace_top_armature)
end
end
_B(_M,"getMotionId",6030)
function clickHandler(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
if a._is_my then
g.alertSuspend:showAlert(lang("translate_1659"))
return
end
local d=a._proxy:getCityId()
a._proxy:sendAttack(d,a._data["pos"],a._enemy_info)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/huntDeer/city/HuntDeerCityPointUI",function(...) module(...,_SU"BaseUI",_PS)
HuntDeerCityProxy=_RM"huntDeer.city.HuntDeerCityProxy"
HuntDeerCityPointItem=_RM"huntDeer.city.HuntDeerCityPointItem"
_proxy=nil
_info=nil
_items=nil
function dispose(a)
a._proxy=nil
a._info=nil
a:removeBindable()
a:removeItems()
super.dispose(a)
end
_B(_M,"removeBindable",2926)
function addBindable(a)
g.mainData.huntDeerData:bindSetter("_trace_pos_change",a.updateLayout,a)
g.mainData.huntDeerData:bindSetter("_my_pos_change",a.updateLayout,a)
end
function removeItems(a)
if not a._items then
return
end
for b,c in pairs(a._items)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
a._items=nil
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=HuntDeerCityProxy:ins()
PER_PAGE_POINT=a._proxy.PER_PAGE_POINT
a:initLayout()
a:addBindable()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_pos")
a._con_size=a._panel:getSize()
a:setSize(a._panel:getSize())
a:addChild(a._panel)
for b=1,PER_PAGE_POINT do
a["_panel_pos"..b]=a._panel:getUIByName("Panel_pos"..b)
end
end
function setPageInfo(a,b)a._page=b a:updateLayout()end
function updateLayout(a)
a:removeItems()
a._items={}
local b=a._proxy:getPosInfoArrayByPage(a._page)
for c=1,PER_PAGE_POINT do
if b[c]then
local d=HuntDeerCityPointItem:new()
d:setData(b[c])
a["_panel_pos"..c]:addChild(d)
table.insert(a._items,d)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/huntDeer/city/HuntDeerCityProxy",function(...) module(...,_SC"BaseProxy",_PS)HuntDeerConst=_RC"HuntDeerConst"HuntDeerUserItem=_RM"huntDeer.item.HuntDeerUserItem"_ins=nil _city_id=nil _page_id=nil _max_pos=nil _occupy_pos_info=nil _my_legion_occupy=nil _rank_data=nil _occupy_guild_num=nil PER_PAGE_POINT=HuntDeerConst.PER_PAGE_POINT
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._occupy_pos_info={}a._max_pos=0 a.bPassFight=1 end
function _moduleRequestMethodName(a)return g.netConst.CS_HUNTDEER_ENTER_CITY end
function _moduleRequestArgs(a)return{a._city_id}end
function essentialData(a)return{g.mainData.huntDeerData,g.mainData.huntDeerTaskData}end
function parseData(a,b)local c=g.databaseManager.huntDeerCityReader:getRowById(a._city_id)a._max_pos=c.total_num a._page_id=1 a._occupy_pos_info[a._city_id]={}if not b then return end a._occupy_pos_info={}a._page_id=b.page or 1 local d=b.max_pos or 0 a._max_pos=math.max(c.total_num,d)a._my_legion_occupy=b.guild_occupy_num or 0 a._rank_data=b.rank_list or{}local e=false local f=0 if a._rank_data[1]then local h=a._rank_data[1].occupy_num or 0 local i=g.databaseManager.huntDeerCityReader:getRowById(a._city_id)if i.min_degree then if h>=i.min_degree then e=true f=h end else e=true f=h end end a._occupy_guild_num=f if e then g.mainData.huntDeerData:updateSignalCityOccupy(a._city_id,a._rank_data[1])else g.mainData.huntDeerData:updateSignalCityOccupy(a._city_id)end local j=a:getTraceEnemy()local k={}local l=b.page_info or{}for m,n in pairs(l)do local o=tonumber(m)local p=HuntDeerUserItem:new()p:setData(n)k[o]=p if p.isMy then g.mainData.huntDeerData:setMyCityId(a._city_id,true)g.mainData.huntDeerData:setMyCityPosition(o,true)end if j and j.pid==p.pid and j.server_id==p.server_id then g.mainData.huntDeerData:setTraceCityId(a._city_id,true)g.mainData.huntDeerData:setTraceCityPosition(o,true)end end a._occupy_pos_info[a._city_id]=k end
_B(_M,"setCityId",552,"getCityId",45)
function setPageId(a,b)a._page_id=b end
function getPageId(a)return a._page_id end
function getMaxPos(a)return a._max_pos end
_B(_M,"checkCurIsOpen",898)
function checkIsInStopTime(a)return g.mainData.huntDeerData:checkIsInStopTime()end
_B(_M,"checkNeedStopTime",1373)
function getOpenDaysEndTime(a)return g.databaseManager.huntDeerConfigReader:getOpenDaysEndTime()end
function checkIsInDoubleTime(a)return g.mainData.huntDeerData:checkIsInDoubleTime()end
_B(_M,"getThisWeekEndTime",902,"getOccupyItemByCityId",1374,"getMyCityId",900)
function getMyCityPosition(a)return g.mainData.huntDeerData:getMyCityPosition()end
_B(_M,"getTraceCityId",903,"getTraceCityPosition",904,"getConvergeCityId",899,"getTraceEnemy",905,"getTaskRed",907,"getTraceRed",906)
function getRankData(a)return a._rank_data end
function getMyLegionOccupy(a)return a._my_legion_occupy end
function getOccupyGuildNum(a)return a._occupy_guild_num end
function getNextAttackTime(a)return g.mainData.huntDeerData:getNextAttackTime()end
function getCurTimeWeek(a)return g.mainData.huntDeerData:getCurTimeWeek()end
function getPageList(a)local b=math.ceil(a._max_pos/PER_PAGE_POINT)local c={}for d=1,b do c[d]=d end return c end
function getPosInfoArrayByPage(a,b)local c=PER_PAGE_POINT*(b-1)+1 local d=PER_PAGE_POINT*b d=math.min(d,a._max_pos)local e={}local f=g.databaseManager.huntDeerCityReader:getRowById(a._city_id)local h=f.quality local i=5 local j=function(a)local b=g.databaseManager.teamReader:getRowById(a)local c for d,e in pairs(b.monsters)do if e[2]==i then return e[1]end end end for k=c,d do local l=g.databaseManager.huntDeerPositionReader:getInfoByPosAndQuality(k,h)local m={}m.pos=k m.dbItem=l if a._occupy_pos_info[a._city_id]and a._occupy_pos_info[a._city_id][k]then m.is_user=true m.info=a._occupy_pos_info[a._city_id][k]else local n=l.position_npc_id local o=g.databaseManager.huntDeerNpcReader:getRowById(n)local p={}p.name=o.rand_name p.hero_id=j(o.npc_group)p.fight_force=o.fight_show m.info=p end table.insert(e,m)end return e end
function sendGetCityInfo(a,b,c)g.network:sendMsg(g.netConst.CS_HUNTDEER_ENTER_CITY,function(b,d)a:parseData(b)if c then c()end end,{b})end
function sendGetRankList(a,b,c)g.network:sendMsg(g.netConst.CS_HUNTDEER_GET_CITYLEGIONRANK,function(d,e)a._rank_data=d.rank_list or{}a._my_legion_occupy=d.occupy_num or 0 local f=false local h=0 if a._rank_data[1]then local i=a._rank_data[1].occupy_num or 0 local j=g.databaseManager.huntDeerCityReader:getRowById(a._city_id)if j.min_degree then if i>=j.min_degree then f=true h=i end else f=true h=i end end a._occupy_guild_num=h if f then g.mainData.huntDeerData:updateSignalCityOccupy(b,a._rank_data[1])else g.mainData.huntDeerData:updateSignalCityOccupy(b)end if c then c()end end,{b})end
function jumpToPage(a,b)local c=math.ceil(a._max_pos/PER_PAGE_POINT)if not b or b<=0 or b>c then return end g.network:sendMsg(g.netConst.CS_HUNTDEER_GET_PAGEINFO,function(c,d)if not a._occupy_pos_info then a._occupy_pos_info={}end a._occupy_pos_info[a._city_id]={}local e=a:getTraceEnemy()for f,h in pairs(c)do local i=tonumber(f)local j=HuntDeerUserItem:new()j:setData(h)a._occupy_pos_info[a._city_id][i]=j if j.isMy then g.mainData.huntDeerData:setMyCityId(a._city_id)g.mainData.huntDeerData:setMyCityPosition(i)end if e and e.pid==j.pid and e.server_id==j.server_id then g.mainData.huntDeerData:setTraceCityId(a._city_id)g.mainData.huntDeerData:setTraceCityPosition(i)end end a._page_id=b sendNotification(g.noteConst.NOTE_HUNTDEER_JUMP_POINT_PAGE)end,{a._city_id,b})end
function checkCanAttack(a,b,c,d)if not b then if d then g.alertSuspend:showAlert(lang"translate_1656")end return end local e=a:checkCurIsOpen()if not e then if d then g.alertSuspend:showAlert(lang"translate_1083")end return false end local f=a:checkIsInStopTime()if f then if a:checkNeedStopTime(b)then if d then g.alertSuspend:showAlert(lang"translate_1657")end return false end end local h=a:getMyCityId()if not h or h<=0 then if d then g.alertSuspend:showAlert(lang"translate_1658")end return false end local i=a:getMyCityPosition()if b==h and c==i then if d then g.alertSuspend:showAlert(lang"translate_1659")end return false end local j=function()local a=g.timeManager:getServerTime()local b=g.mainData.huntDeerData:getNextAttackTime()if a>=b then return true end if d then g.alertSuspend:showAlert(lang"translate_1660")end return false end if h==b then return j()end local k=g.databaseManager.huntDeerCityReader:getRowById(h)local l=k.link_city_id for m,n in pairs(l)do if n==b then return j()end end if d then g.alertSuspend:showAlert(lang"translate_1661")end return false end
function sendAttack(a,b,c,d)if not a:checkCanAttack(b,c,true)then return end local e=a:getMyCityId()local f=a:getMyCityPosition()g.network:sendMsg(g.netConst.CS_HUNTDEER_ATTACK,function(e,f)a:onSendAttack(e,b,c,d)end,{e,f,b,c,d.server_id,d.pid})sendNotification(g.noteConst.NOTE_HUNTDEER_SEND_ATTACK)end
function onSendAttack(a,b,c,d,e)if b.ret=="ok"then local f=g.databaseManager.huntDeerConfigReader:getConfig()local h=b.result g.mainData.huntDeerData:successAttack(1,h)local i={}i.battleRecord=b.br i.battle_bg=f.battle_background i.fightReportId=b.brid i.result=b.result local j={myInfo={name=g.mainData.userdata.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc()},oppoInfo=e}i.myFightData=j local k=g.databaseManager.huntDeerCityReader:getRowById(c)if h then i.city_name=string.format(lang"translate_1662",k.city_name,d)local l=g.databaseManager.huntDeerPositionReader:getInfoByPosAndQuality(d,k.quality)a._my_legion_occupy=b.guild_occupy_num or 0 i.score=l.position_degree i.legion_score=a._my_legion_occupy i.quality=k.quality end local m=b.is_chase if m then local n=f.base_reward i.trace_reward=n i.trace_score=b.score g.mainData.huntDeerData:addMyScore(b.score)g.mainData.huntDeerData:addCostTraceTimes(1)g.rewardManager:addRewardsByFixTb(n,false)end if b.newEnemy then g.mainData.huntDeerData:setTraceCityId(b.newEnemy.enemy_city_id)g.mainData.huntDeerData:setTraceCityPosition(b.newEnemy.enemy_position)end local o=g.timeManager:getServerTime()local p=0 if h then g.mainData.huntDeerData:setMyCityId(c)g.mainData.huntDeerData:setMyCityPosition(d)p=f.spacing_time else p=f.spacing_time local q=g.databaseManager.huntDeerConfigReader:getFailAcitiveTime()if q[1]and q[2]then if o>=q[1]and o<=q[2]then p=f.fail_spacing_time end end end g.mainData.huntDeerData:setNextAttackTime(o+p)if a.bPassFight==0 then i.isJump=true g.battleManager:creatFight(g.fightConst.HUNT_DEER_FIGHT,{data=i})else sendNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY_INFO)end elseif b.ret=="rival_pos_err"then local r=b.position_info if r and r.pid then local s=HuntDeerUserItem:new()s:setData(r)a._occupy_pos_info[c][d]=s else a._occupy_pos_info[c][d]=nil end a:jumpToPage(a._page_id)sendNotification(g.noteConst.NOTE_HUNTDEER_JUMP_POINT_PAGE)g.alertSuspend:showAlert(lang"translate_1663")elseif b.ret=="lock"then g.alertSuspend:showAlert(lang"translate_1664")elseif b.ret=="self_pos_err"then local t=b.position_info g.mainData.huntDeerData:setMyCityId(t.city_id)g.mainData.huntDeerData:setMyCityPosition(t.position)a:jumpToPage(a._page_id)g.alertSuspend:showAlert(lang"translate_1665")end end
function findClosetIds(a,b,c)local d=g.databaseManager.huntDeerCityReader:getRowById(b)local e={[b]=d.link_city_id}local f=false local h={}local i={}local j={}local k=0 while not f do k=k+1 h[k]={}local l={}for m,n in pairs(e)do if not i[m]then i[m]=true h[k][m]=n for o,p in pairs(n)do if p==c then j[m]=true f=true break else local q=g.databaseManager.huntDeerCityReader:getRowById(p)l[p]=q.link_city_id end end end end e=l end if k==1 then return{[b]=true}end local r={}local s={}local t=false local u=k if u>1 and h[u]then while u>1 do local v={}local w={}for x,y in pairs(h[u])do if k>u then for z,A in pairs(y)do if j[A]then v[x]=true if u==2 then t=true end end end elseif k==u then if k==2 then t=true end v=j break end end j=v u=u-1 end end if t then return j end end
function getCloserToTraceCity(a,b)local c=a:getTraceCityId()if not c or c<=0 then return end if b==c then return nil end return a:findClosetIds(b,c)end
function getCloserToConvergeCity(a,b)local c=a:getConvergeCityId()if not c or c<=0 then return end if b==c then return end return a:findClosetIds(b,c)end end)
_R("game/modules/huntDeer/city/HuntDeerCityScene",function(...) module(...,_SU"BaseScene",_PS)HuntDeerCityProxy=_RM"huntDeer.city.HuntDeerCityProxy"BarrageProxy=_RM("barrage.BarrageProxy"):ins()ChatConst=_RC"ChatConst"PageNavigator=require"ui.PageNavigatorUI"ListViewWithPageNavigatorAdapter=require"ui.listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"HuntDeerCityPageItem=_RM"huntDeer.city.HuntDeerCityPageItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"HuntDeerCityLegionCell=_RM"huntDeer.city.HuntDeerCityLegionCell"HuntDeerCityPointUI=_RM"huntDeer.city.HuntDeerCityPointUI"_proxy=nil
function clear(a)if a._page_listAdapter then a._page_listAdapter:dispose()end a._page_listAdapter=nil if a._rank_listAdapter then a._rank_listAdapter:dispose()end a._rank_listAdapter=nil if a._pointUI then a._pointUI:dispose()end a._pointUI=nil a:removeCdTimer()a:removeStopTimer()a:removeAttackTimer()a:removeBindable()a:removeNoter()a._proxy=nil end
function removeNoter(a)removeNotification(g.noteConst.NOTE_HUNTDEER_JUMP_POINT_PAGE,a)removeNotification(g.noteConst.NOTE_HUNTDEER_LINK_CITY,a)removeNotification(g.noteConst.NOTE_HUNTDEER_SEND_ATTACK,a)removeNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE,a)removeNotification(g.noteConst.NOTE_HUNTDEER_QUICK_TRACE,a)removeNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY,a)removeNotification(g.noteConst.NOTE_HUNTDEER_REFRESH_STOP,a)removeNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY_INFO,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_HUNTDEER_JUMP_POINT_PAGE,a.updatePointUI,a)regNotification(g.noteConst.NOTE_HUNTDEER_LINK_CITY,a.receiveLinkCity,a)regNotification(g.noteConst.NOTE_HUNTDEER_SEND_ATTACK,a.receiveSendAttack,a)regNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE,a.updateRed,a)regNotification(g.noteConst.NOTE_HUNTDEER_QUICK_TRACE,a.locateTraceCity,a)regNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY,a.updateLegionInfo,a)regNotification(g.noteConst.NOTE_HUNTDEER_REFRESH_STOP,a.updateRed,a)regNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY_INFO,a.updateInfo,a)end
function removeBindable(a)g.mainData.huntDeerData:unbindSetter("_trace_times_change",a)g.mainData.huntDeerData:unbindSetter("_fight_num_change",a)end
function addBindable(a)g.mainData.huntDeerData:bindSetter("_trace_times_change",a.updateRed,a)g.mainData.huntDeerData:bindSetter("_fight_num_change",a.updateRed,a)end
_B(_M,"removeCdTimer",2562,"removeStopTimer",2566)
function removeAttackTimer(a)if a._attack_timer then g.timerManager:removeTimer(a._attack_timer)end a._attack_timer=nil end
function ctor(a,b)super.ctor(a,b)a._proxy=HuntDeerCityProxy:ins()a._city_id=b a._proxy:setCityId(a._city_id)a._dbItem=g.databaseManager.huntDeerCityReader:getRowById(a._city_id)PER_PAGE_POINT=a._proxy.PER_PAGE_POINT end
_B(_M,"sceneReady",228,"enterShow",2988)
function dataReady(a)a:initLayout()a:addBindable()a:addNoter()a:sceneReady()a:updateAllInfo()end
function resetCityId(a,b)a._city_id=b a._proxy:setCityId(b)a._dbItem=g.databaseManager.huntDeerCityReader:getRowById(a._city_id)a._proxy:sendGetCityInfo(b,function()a:updateAllInfo()end)end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_huntDeer_arena"a._panel:setTouchEnabled(false)a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_legion=a._panel:getUIByName"Label_cityName"a._lb_legion_num=a._panel:getUIByName"Label_zhanlingzhi1"a._lb_time=a._panel:getUIByName"Label_endTime"a._lb_time_des=a._panel:getUIByName"Label_end"a._lb_city_name=a._panel:getUIByName"Label_bigCityName"a._lb_pos_reward=a._panel:getUIByName"Label_jifenNum2"a._lb_my_legion=a._panel:getUIByName"Label_groupName"a._lb_mylegion_num=a._panel:getUIByName"Label_groupScore"a._lb_double1=a._panel:getUIByName"Label_double1"a._lb_double2=a._panel:getUIByName"Label_double2"a._lb_need_occupy=a._panel:getUIByName"Label_minDegreeNum"a._lb_attack_des=a._panel:getUIByName"Label_failTime"a._lb_attack_time=a._panel:getUIByName"Label_failTimeNum"a._lb_none=a._panel:getUIByName"Label_none"a._checkBox_pass=a._panel:getUIByName"CheckBox_pass"g.util.addLabelStroke(a._lb_time)g.util.addLabelStroke(a._lb_legion)g.util.addLabelStroke(a._lb_legion_num)g.util.addLabelStroke(a._lb_city_name)g.util.addLabelStroke(a._lb_pos_reward)g.util.addLabelStroke(a._lb_my_legion)g.util.addLabelStroke(a._lb_mylegion_num)g.util.addLabelStroke(a._lb_double1)g.util.addLabelStroke(a._lb_double2)g.util.addLabelStroke(a._lb_need_occupy)g.util.addLabelStroke(a._lb_attack_time)g.util.addLabelStroke(a._lb_none)a._img_infobg=a._panel:getUIByName"Image_bgSmall2"a._panel_reward=a._panel:getUIByName"Panel_reward"a.pageNavigator=PageNavigator:new()a.pageNavigator:regUI(a._panel:getUIByName"Button_leftPage",a._panel:getUIByName"Button_rightPage",nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)local b=a._panel:getUIByName"ListView_page"a._page_listAdapter=ListViewWithPageNavigatorAdapter:new()a._page_listAdapter:regInfo(b,a.pageNavigator,7,HuntDeerCityPageItem,80,0)a._page_listAdapter:resetMoveTime(.05)a._page_listAdapter:setTouchEndSmoothMove(true)a._btn_rank_open=a._panel:getUIByName"Button_belongRank1"a._img_rank=a._panel:getUIByName"Image_bgSmall1"a._img_rank:setVisible(false)local c=a._panel:getUIByName"ListView_show"a._rank_listAdapter=ListViewWithBaseCellAdapter:new()a._rank_listAdapter:regUI(c,HuntDeerCityLegionCell,30)a._pointUI=HuntDeerCityPointUI:new()a._panel:getUIByName"Panel_position":addChild(a._pointUI)a._img_task_red=a._panel:getUIByName"Image_red"a._img_trace_red=a._panel:getUIByName"Image_red1"a._btn_left=a._panel:getUIByName"Button_left"a._btn_right=a._panel:getUIByName"Button_right"a:initCdTimer()a:initStopTimer()a:initAttackCdTime()local d local e=0 if e<=g.mainData.userdata.vip then local f=g.localDataManager:getNumber(string.format("%s%s","PassHuntDeerFight",g.pid))a._proxy.bPassFight=f or 1 end if a._proxy.bPassFight==1 then d=true else d=false end a._checkBox_pass:setSelectedState(d)local h=function(b,c)AudioEngine.playEffectByID(65)if c==CHECKBOX_STATE_EVENT_SELECTED then local d=0 if d>g.mainData.userdata.vip then g.alertSuspend:showAlert(string.format(lang"translate_2470",d))a._checkBox_pass:setSelectedState(false)return end a._proxy.bPassFight=1 else a._proxy.bPassFight=0 end g.localDataManager:setNumber(string.format("%s%s","PassHuntDeerFight",g.pid),a._proxy.bPassFight)end a._checkBox_pass:addEventListenerCheckBox(h)end
function initCdTimer(a)if not a._proxy:checkNeedStopTime(a._city_id)then a._lb_time_des:setVisible(false)return end a._lb_time_des:setVisible(true)local b=a._proxy:checkCurIsOpen()local c=0 if b then c=a._proxy:getOpenDaysEndTime()end local d=""local e=g.timeManager:getServerTime()local f=c-e if f<=0 then local h=g.databaseManager.huntDeerConfigReader:getOpenDayStopTime()if h[1]and h[2]and e>h[2]then local i=a._proxy:getThisWeekEndTime()if not g.timeUtil:checkTimeIsToday(i)then local j=c+24*3600 local k=g.timeUtil:getDateByTime(j)f=j-e end end end if f>0 then a._left_cd_time=f local l=function()a._left_cd_time=a._left_cd_time-1 local b=g.timeUtil:getTimeStringLongTime(a._left_cd_time,true)a._lb_time:setText(b)end local m=function()a:removeCdTimer()a._lb_time_des:setText(lang"ui_2660")a._lb_time:setText""a:initStopTimer()end a._cd_timer=g.timerManager:addTimer(1,l,m,a._left_cd_time)local n=g.timeUtil:getTimeStringLongTime(a._left_cd_time,true)a._lb_time:setText(n)d=lang"ui_2674"else a._lb_time:setText""end a._lb_time_des:setText(d)a._lb_time:setPositionX(a._lb_time_des:getContentSize().width)end
function initStopTimer(a)if not a._proxy:checkNeedStopTime(a._city_id)then a._lb_time_des:setVisible(false)return end a._lb_time_des:setVisible(true)local b=g.timeManager:getServerTime()local c=g.databaseManager.huntDeerConfigReader:getOpenDayStopTime()a._left_stop_time=0 if c[1]and c[2]then local d=false local e=function()a._left_stop_time=a._left_stop_time-1 end local f=function()a:removeStopTimer()local b=a._proxy:checkCurIsOpen()if b then a:initCdTimer()else local c=g.moduleManager:getCurrentSceneName()if c==g.sceneNameConst.huntDeerCityScene then g.moduleManager.backScene()end end end if c[2]>b and c[1]<=b then a._left_stop_time=c[2]-b end if a._left_stop_time>0 then a._stop_timer=g.timerManager:addTimer(1,e,f,a._left_stop_time)a._lb_time_des:setText(lang"ui_2660")a._lb_time:setText""end end end
function initAttackCdTime(a)a:removeAttackTimer()local b=g.timeManager:getServerTime()local c=a._proxy:getNextAttackTime()if c>b then a._left_attack_time=c-b local d=function()a._left_attack_time=a._left_attack_time-1 a._lb_attack_time:setText(g.timeUtil:getTimeString(a._left_attack_time))end local e=function()a:removeAttackTimer()a._lb_attack_des:setVisible(false)end a._attack_timer=g.timerManager:addTimer(1,d,e,a._left_attack_time)a._lb_attack_time:setText(g.timeUtil:getTimeString(a._left_attack_time))a._lb_attack_des:setVisible(true)else a._lb_attack_des:setVisible(false)end end
function updateAllInfo(a)a:updateCityInfo()a:updateLegionInfo()a:updateRankList()a:updatePointUI()a:updatePageList()a:updateRed()end
function updateCityInfo(a)if a._dbItem.min_degree>0 then a._lb_need_occupy:setVisible(true)a._lb_need_occupy:setText(a._dbItem.min_degree)else a._lb_need_occupy:setVisible(false)end local b=false a._lb_city_name:setText(a._dbItem.city_name)local c=ccc3(g.qualityColourConst.getColourByQualityId(a._dbItem.quality))a._lb_city_name:setColor(c)local d=a._proxy:getCurTimeWeek()local e=a._dbItem["city_belong_award1_day"..d]if e and#e>0 then a._panel_reward:setVisible(true)a._lb_none:setVisible(false)for f=1,2 do local h=a._panel:getUIByName("Image_rewardItem"..f)local i=a._panel:getUIByName("Label_rewardItem"..f)g.util.addLabelStroke(i)local j=e[f]if j then h:setVisible(true)i:setVisible(true)local k=1 local l if j[1]==g.priceTypeConst.ITEM then local m=g.itemFactory:getItemTypeByTid(j[2])local n=g.itemFactory:getReadMap()[m]local o=n:getRowById(j[2])l=g.resPathConst.Icon..o.small_pic..".png"k=.3 else l=g.priceIconFactory:getPriceIconPath(j[1])end if l then h:loadTexture(l)end h:setScale(k)i:setText(j[3])else h:setVisible(false)i:setVisible(false)end end local p=a._panel:getUIByName"Label_jifenNum1"p:setText(a._dbItem["city_belong_award2_day"..d]or"0")else a._panel_reward:setVisible(false)a._lb_none:setVisible(true)b=true end local q=false local r=g.databaseManager.huntDeerConfigReader:getNoneOccupyRewardWeek()if r then for s,t in pairs(r)do if d==t then q=true break end end end local u=a._proxy:getMyCityId()if not q and u==a._city_id then local v=a._proxy:getMyCityPosition()if v then local w=g.databaseManager.huntDeerPositionReader:getInfoByPosAndQuality(v,a._dbItem.quality)local x=w.position_award a._lb_pos_reward:setText(x)else a._lb_pos_reward:setText"0"end else a._lb_pos_reward:setText"0"end local y=a._proxy:checkIsInDoubleTime()a._lb_double1:setVisible(y)local z=a._proxy:getPageList()or{}a._page_listAdapter:refreshData(z)local A=210 if b and q then A=130 else if b or q then A=185 end end a._img_infobg:setSize(CCSize(a._img_infobg:getSize().width,A))end
function updateLegionInfo(a)local b=a._proxy:getOccupyItemByCityId(a._city_id)local c=a._proxy:getOccupyGuildNum()local d=a._proxy:getMyLegionOccupy()local e=g.mainData.legionData:getGuildID()if b then a._lb_legion:setText(b.guild_name)if b.is_mylegion then local f=math.max(c,d)a._lb_legion_num:setText(string.format(lang"translate_1668",f))a._lb_mylegion_num:setText(string.format(lang"translate_1668",f))else a._lb_legion_num:setText(string.format(lang"translate_1668",c))if e then a._lb_mylegion_num:setText(string.format(lang"translate_1668",d))else a._lb_mylegion_num:setText""end end else a._lb_legion:setText(lang"translate_1669")a._lb_legion_num:setText""if e then a._lb_mylegion_num:setText(string.format(lang"translate_1668",d))else a._lb_mylegion_num:setText""end end a._lb_my_legion:setText(g.mainData.legionData:getGuildName())end
function updateRankList(a)local b=a._proxy:getRankData()or{}a._rank_listAdapter:resetData(b)a:updateLegionInfo()end
function updatePointUI(a)if a._pointUI then a:updatePageList()local b=a._proxy:getPageId()a._pointUI:setPageInfo(b)end end
function updatePageList(a)local b=a._proxy:getPageId()a._page_listAdapter:resetPage(b)a._page_listAdapter:selectedIndex(b,false)a._btn_left:setVisible(true)a._btn_right:setVisible(true)if b==1 then a._btn_left:setVisible(false)end local c=a._proxy:getPageList()or{}if b==#c then a._btn_right:setVisible(false)end end
_B(_M,"updateRed",4286)
function receiveLinkCity(a,b)local c=b.data if c then a:resetCityId(c)g.moduleManager.close(g.panelNameConst.huntDeerCityLinkTip)end end
function locateTraceCity(a)local b=a._proxy:getTraceCityId()if b then if a._city_id==b then local c=a._proxy:getTraceCityPosition()local d=math.ceil(c/PER_PAGE_POINT)a._proxy:jumpToPage(d)else a:closeHandler()end end end
_B(_M,"closeHandler",531)
function closeRankHandler(a)local b=CCArray:create()local c=CCScaleTo:create(.01,.3,1)b:addObject(c)local d=CCCallFunc:create(function()a._img_rank:setVisible(false)a._btn_rank_open:setVisible(true)end)b:addObject(d)a._img_rank:runAction(CCSequence:create(b))end
function openRankHandler(a)a._proxy:sendGetRankList(a._city_id,function()a._btn_rank_open:setVisible(false)a._img_rank:setVisible(true)a._img_rank:setScale(.1)a._img_rank:runAction(CCScaleTo:create(.01,1))a:updateRankList()end)end
function leftHandler(a)local b=a._proxy:getPageId()a._proxy:jumpToPage(b-1)end
function rightHandler(a)local b=a._proxy:getPageId()a._proxy:jumpToPage(b+1)end
function createTabEvent(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_task=function()g.moduleManager.open(g.panelNameConst.huntDeerTaskPanel)end b.Button_ranklist=function()g.moduleManager.open(g.panelNameConst.huntDeerRankPanel)end b.Button_zhuijiling=function()g.moduleManager.open(g.panelNameConst.huntDeerTracePanel)end b.Button_linkCity=function()g.moduleManager.open(g.panelNameConst.huntDeerCityLinkTip,a._city_id)end b.Button_belongRank=function()a:closeRankHandler()end b.Button_belongRank1=function()a:openRankHandler()end b.Button_left=function()a:leftHandler()end b.Button_right=function()a:rightHandler()end b.Button_zhenfa=function()g.moduleManager.open(g.panelNameConst.formationPanel)end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_task=g.soundConst.SOUND_TASK b.Button_ranklist=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhuijiling=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_linkCity=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_belongRank=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_belongRank1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_zhenfa=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function receiveSendAttack(a,b)a._is_send_attack=true end
function updateInfo(a)if a._is_send_attack then local b=a._proxy:getMyCityId()local c=a._proxy:getMyCityPosition()local d=math.ceil(c/PER_PAGE_POINT)local e=a._proxy:getPageId()a:updateAllInfo()if a._city_id~=b then a._proxy:jumpToPage(e)else a._proxy:jumpToPage(d)end end a._is_send_attack=nil a:initAttackCdTime()end
function backScene(a)super.backScene(a)if a._is_send_attack then local b=a._proxy:getMyCityId()local c=a._proxy:getMyCityPosition()local d=math.ceil(c/PER_PAGE_POINT)local e=a._proxy:getPageId()a:updateAllInfo()if a._city_id~=b then a._proxy:jumpToPage(e)else a._proxy:jumpToPage(d)end end a._is_send_attack=nil a:initAttackCdTime()end end)
_R("game/modules/huntDeer/item/HuntDeerCityDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function parseDB2Dto(a,b)
if b==nil then
Logger.showTrace("HuntDeerCityDto parseDB2Dto dtTable is nil");
return
end
a.id=b["id"]
a.city_name=b["city_name"]
a.link_city_ids=b["link_city_id"]
a.quality=b["quality"]
a.pic=b["pic_big"]
a.loaction=b["loaction"]
a.total_num=b["total_num"]
a.is_big=false
if b["is_big"]and b["is_big"]==1 then
a.is_big=true
end
end end)
_R("game/modules/huntDeer/item/HuntDeerOccupyItem",function(...) module(...,seeall("lib.Class"),_PS)
guild_name=nil
guild_icon=nil
guild_id=nil
occupy_city_id=nil
is_mylegion=nil
_B(_M,"ctor",944)
function setData(a)
a.guild_name=" "
a.guild_id=0
a.guild_icon=0
a.occupy_city_id=nil
end
function updateStatus(a,b,c)
a.guild_name=b["guild_name"]
a.guild_id=tonumber(b["guild_id"])
a.guild_icon=tonumber(b["guild_icon"])or 0
if a.guild_icon==0 then
a.guild_icon=1
end
a.group_id=b["group_id"]
a.occupy_city_id=c
local d=0
if b["group_id"]and string.len(b["group_id"])>0 then
local e=string.sub(b["group_id"],5,-1)
if string.find(e,"_")then
local f=g.util:split(e,"_")
d=(tonumber(f[1])or 0)+(tonumber(f[2])or 0)
else
d=tonumber(e)
end
end
a.serverName=string.format(".s%s",d%10000)
a:checkIsMyLegion()
end
function checkIsMyLegion(a)
local b=g.mainData.userdata.group_id
local c=g.mainData.legionData:getGuildID()or 0
if c==a["guild_id"]and b==a["group_id"]then
a.is_mylegion=true
end
end
function updateStatusPush(a,b)
a.guild_id=tonumber(b[1])
a.guild_name=b[2]
a.occupy_city_id=tonumber(b[5])
a.guild_icon=tonumber(b[6])
end end)
_R("game/modules/huntDeer/item/HuntDeerUserItem",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function setData(a,b,c,d)
a.name=b["uname"]
a.guild_name=b["guild_name"]
a.level=b["level"]
a.vip=b["vip"]
a.fight_force=b["fight_force"]
a.dress_id=b["dress_id"]
a.server_id=b["server_id"]or 0
a.utid=b["utid"]
a.pid=b["pid"]
a.guild_icon=b["guild_icon"]
a.quality=b["quality"]
a.serverName=string.format(".s%s",a.server_id%10000)
a.isMy=a:checkIsMy()
end
function checkIsMy(a)
local b=g.mainData.userdata.server_id
local c=g.mainData.userdata.pid
local d=b..c
return d==(a.server_id..a.pid)
end end)
_R("game/modules/huntDeer/map/HuntDeerMap",function(...) module(...,_SU"BaseUI",_PS)
mapPicUrl={"jsonUI/publicSource/big/public_big_huntDeerLeft.jpg","jsonUI/publicSource/big/public_big_huntDeerRight.jpg"}
HuntDeerMapItem=_RM"huntDeer.map.HuntDeerMapItem"
SpecialLayer=_RU"SpecialLayer"
HuntDeerProxy=_RM"huntDeer.HuntDeerProxy"
_lst_select_city=nil
_lst_trace_id=nil
function dispose(a)
a._lst_select_city=nil
a._lst_trace_id=nil
a._proxy=nil
a:removeNoter()
a:removeBindable()
a:clearMapCells()
super.dispose(a)
end
_B(_M,"clearMapCells",3911,"removeBindable",2926)
function addBindable(a)
g.mainData.huntDeerData:bindSetter("_trace_pos_change",a.receiveTrace,a)
g.mainData.huntDeerData:bindSetter("_my_pos_change",a.updateMapCell,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_HUNTDEER_CONVERGE_STATUS,a)
removeNotification(g.noteConst.NOTE_HUNTDEER_SELECT_CONVERGE,a)
removeNotification(g.noteConst.NOTE_HUNTDEER_SET_CONVERGE,a)
removeNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_HUNTDEER_CONVERGE_STATUS,a.mapCellConvergeStatus,a)
regNotification(g.noteConst.NOTE_HUNTDEER_SELECT_CONVERGE,a.receiveSelectConverge,a)
regNotification(g.noteConst.NOTE_HUNTDEER_SET_CONVERGE,a.receiveSetConverge,a)
regNotification(g.noteConst.NOTE_HUNTDEER_UPDATE_CITY,a.receiveUpdateCitys,a)
end
function ctor(a,b,...)
super.ctor(a,b,...)
a._proxy=HuntDeerProxy:ins()
a._lst_trace_id=a._proxy:getTraceCityId()
a._bgLayer=CCLayer:create()
a._treeLayer=SpecialLayer:new()
a._townLayer=SpecialLayer:new({spritePath="jsonUI/uiSourcePkg/huntDeer.pvr.ccz",spriteNum=200})
a._manLayer=CCLayer:create()
a:addChild(a._bgLayer,1)
a:addChild(a._treeLayer,2)
a:addChild(a._townLayer,3)
a:addChild(a._manLayer,4)
local c=a:getTouchPriority()
a._bgLayer:setTouchPriority(c-1)
a._treeLayer:setTouchPriority(c-2)
a._townLayer:setTouchPriority(c-3)
a._manLayer:setTouchPriority(c-4)
a:createMapBg()
a:createMapCell()
a:addNoter()
a:addBindable()
end
_B(_M,"createMapBg",6999)
function createMapCell(a)
a._mapCells={}
local b=a._proxy:getShowCityList()
for c,d in pairs(b)do
local e=HuntDeerMapItem:new({data=d})
local f=e:getContentSize()
e:setCellPosition(ccp(d.loaction[1]-f.width/2,d.loaction[2]-f.height/2))
a._townLayer._bathSprite:addChild(e._shadow_sprite)
a._townLayer._bathSprite:addChild(e._touch_city_sprite)
a._townLayer._bathSprite:addChild(e._cityBg_sprite)
a._townLayer._layer:addChild(e)
e:regDownffectParent(a._townLayer._effectLayer)
e:regUpEffectPanel(a._townLayer._layer)
e:regBatchDownEffectPanel(a._townLayer._bathDown)
e:regBatchEffectPanel(a._townLayer._bath)
a._mapCells[d.id]=e
end
end
function updateMapCell(a)
if not a._mapCells then
return
end
for b,c in pairs(a._mapCells)do
c:updateLayer()
end
end
function receiveUpdateCitys(a,b)
if not a._mapCells then
return
end
if b and b["data"]then
local c=b["data"]or{}
for d,e in pairs(c)do
if a._mapCells[item]then
a._mapCells:updateLayer()
end
end
end
end
function mapCellConvergeStatus(a)
local b=a._proxy:getIsSetConverge()
if b then
a._lst_select_city=a._proxy:getSelectConvergeCity()
end
for c,d in pairs(a._mapCells)do
d:convergeStatusChange(b)
end
end
function receiveSelectConverge(a,b)
local c=b["data"]
if not c or not a._mapCells then
return
end
if a._lst_select_city and a._mapCells[a._lst_select_city]then
local d=a._mapCells[a._lst_select_city]
d:removeConvergeTag()
end
local e=c["city_id"]
local f=c["is_select"]
local g=a._mapCells[e]
if g then
if f then
g:addConvergeTag()
else
g:removeConvergeTag()
end
end
if f then
a._proxy:setSelectConvergeCity(e)
else
a._proxy:setSelectConvergeCity()
end
a._lst_select_city=e
end
function receiveSetConverge(a)
local b=a["data"]
if not b or not self._mapCells then
return
end
local c=self._proxy:getIsSetConverge()
for d,e in pairs(self._mapCells)do
e:convergeStatusChange(c)
end
local f=b["lst_id"]
if f and self._mapCells[f]then
local g=self._mapCells[f]
g:updateArmatures()
end
local h=self._proxy:getConvergeCityId()
if h and self._mapCells[h]then
local i=self._mapCells[h]
i:updateArmatures()
end
end
function receiveTrace(a)
if not a._mapCells then
return
end
local b=a._proxy:getTraceCityId()
if a._lst_trace_id then
if a._lst_trace_id==b then
return
else
local c=a._mapCells[a._lst_trace_id]
if c then
c:removeTraceArmature()
end
end
end
local d=a._mapCells[b]
if d then
d:addTraceArmature()
end
a._lst_trace_id=b
end
_B(_M,"createInstance",198) end)
_R("game/modules/huntDeer/map/HuntDeerMapItem",function(...) module(...,_SU"BaseUI",_PS)HuntDeerProxy=_RM"huntDeer.HuntDeerProxy"TouchSprite=require"ui.touchSprite.TouchSprite"UIEffectUtil=require"ui.UIEffectUtil"SMALL_CITY_DIS={0,30,10,0,-10,-20}EFFECT_DIS={0,-20,-10,0,30,40}SET_EFFECT={"","chengchiTX_lv","chengchiTX_lan","chengchiTX_zi","chengchiTX_cheng","chengchiTX_hong"}MOVE_DIS=20 _show_legion=nil
_B(_M,"createInstance",198)
function dispose(a)a:removeArmatures()a._box_sprite=nil a._proxy=nil a._data=nil a._panel=nil a._isSending=false a._down_effect_parent=nil if a._touch_city_sprite then a._touch_city_sprite:removeFromParentAndCleanup(true)end a._touch_city_sprite=nil super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b)a._data=b.data a._proxy=HuntDeerProxy:ins()a:dataReady()end
function dataReady(a)a:initLayout()a:setData(a._data)end
function removeArmatureFun(a,b)if not tolua.isnull(b)then b:removeFromParentAndCleanup(true)end b=nil return end
function removeConvergeTag(a)a:removeArmatureFun(a._converge_armature)a._converge_armature=nil if a._converge_qizi_armature then a._converge_qizi_armature:dispose()a._converge_qizi_armature:removeFromParentAndCleanup(true)end a._converge_qizi_armature=nil a:addSetConvergeAramture()end
function removeSetConvergeArmature(a)a:removeArmatureFun(a._set_armature)a._set_armature=nil a:removeArmatureFun(a._set_down_armature)a._set_down_armature=nil end
function removeTraceArmature(a)a:removeArmatureFun(a._trace_armature)a._trace_armature=nil a:removeArmatureFun(a._trace_top_armature)a._trace_top_armature=nil end
function removeArmatures(a)a._occupy_armature=a:removeArmatureFun(a._occupy_armature)a._occupy_up_armature=a:removeArmatureFun(a._occupy_up_armature)a._sword_armature=a:removeArmatureFun(a._sword_armature)a._converge_armature=a:removeArmatureFun(a._converge_armature)if a._converge_qizi_armature then a._converge_qizi_armature:dispose()a._converge_qizi_armature:removeFromParentAndCleanup(true)end a._converge_qizi_armature=nil a._trace_armature=a:removeArmatureFun(a._trace_armature)a._trace_top_armature=a:removeArmatureFun(a._trace_top_armature)a:removeSetConvergeArmature()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_huntDeer_building"a:addChild(a._panel)a._lb_city_name=a._panel:getUIByName"Label_cityName"a._img_legion_bg=a._panel:getUIByName"Image_nameBg"a._panel_city_name=a._panel:getUIByName"Panel_cityName"a._lb_legion_name=a._panel:getUIByName"Label_clanName"a._panel_shadow=a._panel:getUIByName"Panel_shadow"a._panel_city=a._panel:getUIByName"Panel_location"a._panel_effect=a._panel:getUIByName"Panel_texiao"a._img_icon=a._panel:getUIByName"Image_6"g.util.addLabelStroke(a._lb_city_name,ccc3(0,0,0))a._name_pos=ccp(a._lb_city_name:getPosition())a._legion_pos=ccp(a._img_legion_bg:getPosition())end
function setData(a,b)a._data=b a:setContentSize(a._panel:getSize())a._lb_city_name:setText(a._data.city_name)a._lb_city_name:setPositionY(a._name_pos.y+SMALL_CITY_DIS[a._data.quality])a._img_legion_bg:setPositionY(a._legion_pos.y+SMALL_CITY_DIS[a._data.quality])a._lb_city_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))local c=string.format("jsonUI/uiSource/huntDeer/%s.png",a._data.pic)local d=string.format("jsonUI/uiSource/huntDeer/%s.png",a._data.quality)local e=string.format("jsonUI/uiSource/huntDeer/shadow%s.png",a._data.quality)a._shadow_sprite=CCSprite:create(e)a._cityBg_sprite=CCSprite:create(d)a._touch_city_sprite=TouchSprite:new{creater=function()return CCSprite:create(c)end}a._isSending=false a._touch_city_sprite:registerTouchEvent(function(b,c,d)if b==1 then a.oldp=ccp(c,d)a.ismove=false a._touch_city_sprite:setScale(.9)g.util:shader(a._touch_city_sprite,1,true,true)AudioEngine.playEffectByID(g.soundConst.SOUND_CLICK_BUILD)else if b==2 then if a.ismove==false then local e=ccp(c,d)a.ismove=a:_isMove(a.oldp,e)end elseif b==3 then if a.ismove==false then if a._proxy:getIsSetConverge()then a:selectConvergeHandler()else if a._isSending==false then a._isSending=true a:enterCityHandler()end local f=function()a._isSending=false end g.uiEffectUtil:delayDoCallback(a,1,f)end end a.oldp=nil a.ismove=false else a.oldp=nil a.ismove=false end if not a.ismove then a._touch_city_sprite:setScale(1)g.util:shader(a._touch_city_sprite,0,true)end end end)a:updateLayer()end
function regDownffectParent(a,b)a._down_effect_parent=b if a._occupy_armature then a._down_effect_parent:addChild(a._occupy_armature,1)end if a._converge_armature then a._down_effect_parent:addChild(a._converge_armature,1)end if a._trace_armature then a._down_effect_parent:addChild(a._trace_armature,1)end end
function regUpEffectPanel(a,b)a._up_effect_parent=b end
function regBatchEffectPanel(a,b)a._batch_effect_panel=b end
function regBatchDownEffectPanel(a,b)a._batch_dwon_effect_panel=b end
function updateLayer(a)if not a._data then return end a:updateLegionInfo()a:updateArmatures()end
function updateLegionInfo(a)a._show_legion=false local b=a._proxy:getOccupyItemByCityId(a._data.id)if b then a._lb_legion_name:setText(b.guild_name..b.serverName)a._img_icon:loadTexture(g.databaseManager.clanIconReader:getIconPathById(b.guild_icon))if b.is_mylegion then a._img_icon:loadTexture(g.databaseManager.clanIconReader:getIconPathById(g.mainData.legionData:getGuildIconId()or b.guild_icon))end a._show_legion=true end a._img_legion_bg:setVisible(a._show_legion)end
function updateArmatures(a)a:removeArmatures()a._can_attack=a._proxy:checkIsAttackCity(a._data.id)local b=a._proxy:getConvergeCityId()if b and b==a._data.id then a:addConvergeAramture()end local c=a._proxy:getTraceCityId()if c and c==a._data.id then a:addTraceArmature()end local d=a._proxy:getMyCityId()if d and d==a._data.id then a:addOccupyArmature()elseif a._can_attack then a:addSwordArmature()end end
function addOccupyArmature(a)if not a._occupy_armature then local b=CCArmature:create"chengchijiemianTX_wodeweizhi_down"local c=b:getAnimation()c:play("chengchijiemianTX_wodeweizhi_down",-1,-1,1)a._occupy_armature=b end if a._down_effect_parent and not tolua.isnull(a._down_effect_parent)then a._down_effect_parent:addChild(a._occupy_armature,1)local d=ccp(a._panel_effect:getPosition())local e=ccp(a._cellPos.x+d.x,a._cellPos.y+d.y+20)a._occupy_armature:setPosition(e)end if not a._occupy_up_armature then a._occupy_up_armature=CCArmature:create"chengchijiemianTX_wodeweizhi_up"local f=a._occupy_up_armature:getAnimation()f:play("chengchijiemianTX_wodeweizhi_up",-1,-1,1)a:addChild(a._occupy_up_armature)a._occupy_up_armature:setPosition(ccp(100,70+EFFECT_DIS[a._data.quality]))end end
function addSwordArmature(a)if not a._sword_armature then local b=CCArmature:create"fubenjian"local c=b:getAnimation()c:play("fubenjian",-1,-1,1)b:setAnchorPoint(ccp(.5,.5))a._sword_armature=b a:addChild(a._sword_armature)a._sword_armature:setPosition(ccp(100,220+EFFECT_DIS[a._data.quality]))end end
function addConvergeAramture(a,b)if not a._converge_armature then local c=CCArmature:create"chengchijiemianTX_jihuo"local d=c:getAnimation()d:play("chengchijiemianTX_jihuo",-1,-1,1)a._converge_armature=c end if a._down_effect_parent and not tolua.isnull(a._down_effect_parent)then a._down_effect_parent:addChild(a._converge_armature,1)local e=ccp(a._panel_effect:getPosition())local f=ccp(a._cellPos.x+e.x,a._cellPos.y+e.y+20)a._converge_armature:setPosition(f)end if not a._converge_qizi_armature then local h=g.spineSpriteManager:getEffectSprite("jihuoda_qizhi","jihuoda_qizhi",1)h:setAnchorPoint(ccp(0,.5))if b then h:playAnimation("qizhi_yundong",false)h:addEventListener(g.spineEventConst.COMPLETE_EVENT,function()h:playAnimation("qizhi_yuandi",true)end)else h:playAnimation("qizhi_yuandi",true)end a:addChild(h)a._converge_qizi_armature=h a._converge_qizi_armature:setPosition(ccp(160,130+EFFECT_DIS[a._data.quality]))a._converge_qizi_armature=h end end
function addTraceArmature(a)if not a._trace_armature then local b=CCArmature:create"chengchijiemianTX_xuanshang"local c=b:getAnimation()c:play("chengchijiemianTX_xuanshang",-1,-1,1)a._trace_armature=b end if a._down_effect_parent and not tolua.isnull(a._down_effect_parent)then a._down_effect_parent:addChild(a._trace_armature,1)local d=ccp(a._panel_effect:getPosition())local e=ccp(a._cellPos.x+d.x,a._cellPos.y+d.y+20)a._trace_armature:setPosition(e)end if not a._trace_top_armature then local f=CCArmature:create"chengchijiemianTX_zhuijiling"local g=f:getAnimation()g:play("chengchijiemianTX_zhuijiling",-1,-1,1)a._trace_top_armature=f a:addChild(a._trace_top_armature)a._trace_top_armature:setPosition(ccp(100,80+EFFECT_DIS[a._data.quality]))end end
function setOtherArmatureVisible(a,b)local c=function(a)if a and not tolua.isnull(a)then a:setVisible(b)end end c(a._sword_armature)c(a._trace_armature)c(a._trace_top_armature)c(a._occupy_armature)c(a._occupy_up_armature)end
function addSetConvergeAramture(a)a:removeSetConvergeArmature()if a._batch_effect_panel then local b=SET_EFFECT[a._data.quality].."_up"local c=CCArmature:create(b)local d=c:getAnimation()d:play(b,-1,-1,1)a._set_armature=c a._batch_effect_panel:addChild(a._set_armature)local e=ccp(a._cellPos.x+a._panel_city:getPositionX(),a._cellPos.y+a._panel_city:getPositionY())a._set_armature:setPosition(e)end if a._batch_dwon_effect_panel then local f=SET_EFFECT[a._data.quality].."_down"local g=CCArmature:create(f)local h=g:getAnimation()h:play(f,-1,-1,1)a._set_down_armature=g a._batch_dwon_effect_panel:addChild(a._set_down_armature)local i=ccp(a._cellPos.x+a._panel_city:getPositionX(),a._cellPos.y+a._panel_city:getPositionY())a._set_down_armature:setPosition(i)end end
function convergeStatusChange(a,b)if b then a:setOtherArmatureVisible(false)local c=a._proxy:getConvergeCityId()if c and c==a._data.id then a:removeSetConvergeArmature()else a:addSetConvergeAramture()end else a:setOtherArmatureVisible(true)a:removeConvergeTag()a:removeSetConvergeArmature()local d=a._proxy:getConvergeCityId()if d and d==a._data.id then a:addConvergeAramture()end end end
function addConvergeTag(a)a:addConvergeAramture(true)a:removeSetConvergeArmature()end
function selectConvergeHandler(a)local b=a._data.id local c=a._proxy:getSelectConvergeCity()local d={}if c then if c~=b then d.is_select=true else d.is_select=false end else d.is_select=true end d.city_id=b sendNotification(g.noteConst.NOTE_HUNTDEER_SELECT_CONVERGE,d)end
function enterCityHandler(a)g.moduleManager.open(g.sceneNameConst.huntDeerCityScene,a._data.id,true)end
function setCellPosition(a,b)a._cellPos=b a:setPosition(b)a._touch_city_sprite:setPosition(ccp(b.x+a._panel_city:getPositionX(),b.y+a._panel_city:getPositionY()))a._shadow_sprite:setPosition(ccp(b.x+a._panel_shadow:getPositionX(),b.y+a._panel_shadow:getPositionY()))local c=ccp(b.x+a._panel_city_name:getPositionX(),b.y+a._panel_city_name:getPositionY())c.y=c.y+SMALL_CITY_DIS[a._data.quality]a._cityBg_sprite:setPosition(c)local d=ccp(b.x+a._panel_effect:getPositionX(),b.y+a._panel_effect:getPositionY()+20)if a._occupy_armature then a._occupy_armature:setPosition(d)end if a._converge_armature then a._converge_armature:setPosition(d)end if a._trace_armature then a._trace_armature:setPosition(d)end end
_B(_M,"_isMove",3282,"_dis",5718) end)
_R("game/modules/huntDeer/rank/HuntDeerRankPanel",function(...) module(...,_SU"BasePanel",_PS)
HuntDeerRankProxy=_RM"huntDeer.rank.HuntDeerRankProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HuntDeerRewardCell=_RM"huntDeer.rank.HuntDeerRewardCell"
HuntDeerRankUserCell=_RM"huntDeer.rank.HuntDeerRankUserCell"
HuntDeerProxy=_RM"huntDeer.HuntDeerProxy"
TabButtonList=_RU"TabButtonList"
_B(_M,"dispose",4236)
function ctor(a,b,c)
super.ctor(a)
a._type=c or 1
a._proxy=HuntDeerRankProxy:ins()
a._proxy:setType(a._type)
a._proxy:sendGetListInfo(a._type,function()
a:dataReady()
end)
end
_B(_M,"dataReady",2524)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_rankList")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_person=a._panel:getUIByName("Button_reward")
a._btn_legion=a._panel:getUIByName("Button_title")
a._btn_benfu=a._panel:getUIByName("Button_personalReward")
a._btn_zhanqu=a._panel:getUIByName("Button_rank")
a.tabButtons=TabButtonList:new()
local b={a._btn_person,a._btn_legion,a._btn_benfu,a._btn_zhanqu}
local c={}
c[a._btn_person]=function()a:swithHanlder(1)end
c[a._btn_legion]=function()a:swithHanlder(2)end
c[a._btn_benfu]=function()a:swithHanlder(3)end
c[a._btn_zhanqu]=function()a:swithHanlder(4)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setDefaultSelect(a._btn_person)
a._lb_rank=a._panel:getUIByName("Label_rankNum")
g.util.addLabelStroke(a._lb_rank)
a._lb_target=a._panel:getUIByName("Label_rankNum_target")
g.util.addLabelStroke(a._lb_target)
a._lb_score_name=a._panel:getUIByName("Label_jifen")
a._lb_score=a._panel:getUIByName("Label_jifenNum")
g.util.addLabelStroke(a._lb_score_name)
g.util.addLabelStroke(a._lb_score)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_view=a._panel:getUIByName("ListView_show")
a._list_adapter:regUI(a._list_view,HuntDeerReportCityCell,60,5)
a._list_cell={HuntDeerRankUserCell,HuntDeerRankUserCell,HuntDeerRewardCell,HuntDeerRewardCell}
a._cell_hights={140,140,170,170}
end
_B(_M,"updateList",7654)
function updateReward(a)
local b=a._proxy:getMyRankByType(a._type)
local c=a._proxy:getTargetRankByType(a._type)
if b>0 then
a._lb_rank:setText(b)
else
a._lb_rank:setText(lang("armRecuit_9"))
end
a._lb_target:setText(c)
local d=""
local e=0
local f=HuntDeerProxy:ins()
d=lang("translate_1688")
e=f:getMyLegionScore()
a._lb_score_name:setText(d)
a._lb_score:setText(e)
end
_B(_M,"swithHanlder",2463,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.huntDeerRankPanel end end)
_R("game/modules/huntDeer/rank/HuntDeerRankProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
_type=nil
_reward_scan_info=nil
_my_user_rank=0
_my_leigon_rank=0
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3,"essentialData",682,"parseData",36)
function setType(a,b)a._type=b end
function getType(a)return a._type end
function initRankData(a,b,c)
if not a._rank_info then
a._rank_info={}
end
if not b or not c then
a._rank_info[c]={}
return
end
if c==1 then
a._my_user_rank=b["self_rank"]
elseif c==2 then
a._my_leigon_rank=b["self_rank"]
end
local d={}
for e,f in ipairs(b["rank_list"])do
local g={}
for h,i in pairs(f)do
g[h]=i
end
g["rank_num"]=e
d[e]=g
end
a._rank_info[c]=d
end
function sendGetListInfo(a,b,c)
local d=nil
if b==1 then
d=g.netConst.CS_HUNTDEER_GET_USERRANK
elseif b==2 then
d=g.netConst.CS_HUNTDEER_GET_GUILDRANK
end
if d then
g.network:sendMsg(d,function(d,e)
a:initRankData(d,b)
if c then
c()
end
end,{})
end
end
_B(_M,"getDatatListByType",6119)
function getRewardScanData(a,b)
local c=nil
local d=nil
if b==3 then
d=g.databaseManager.huntDeerBenfuReader
elseif b==4 then
d=g.databaseManager.huntDeerZhanquReader
end
local e={}
local f=d:getAllIds()
for h,i in ipairs(f)do
local j=d:getRowById(i)
local k={}
k["rank"]=j["rank"]
k["reward"]=j["reward"]
table.insert(e,k)
end
return e
end
function getMyRankByType(a,b)
local c=nil
local d=nil
if b==1 or b==3 then
c=a._my_user_rank
d=g.databaseManager.huntDeerBenfuReader
else
c=a._my_leigon_rank
d=g.databaseManager.huntDeerZhanquReader
end
return c
end
function getTargetRankByType(a,b)
local c=nil
local d=a:getMyRankByType(b)
if b==1 or b==3 then
c=g.databaseManager.huntDeerBenfuReader
else
c=g.databaseManager.huntDeerZhanquReader
end
local e=c:getAllIds()
local f=nil
for h,i in ipairs(e)do
local j=c:getRowById(i)
local k=j["rank"]
if d>=k[1]and d<=k[2]then
if h==1 then
f=i
end
break
end
f=i
end
if f then
local l=c:getRowById(f)
return l["rank"][2],l["reward"]
end
end
_B(_M,"clearData",111) end)
_R("game/modules/huntDeer/rank/HuntDeerRankUserCell",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
HuntDeerRankProxy=_RM"huntDeer.rank.HuntDeerRankProxy"
_B(_M,"dispose",2509,"removeHeadIcon",2228)
function getContentPanel(a)return g.baseJsonUI:new("UI_huntDeer_rankListPersonalCell")end
function ctor(a,b,...)
super.ctor(a)
a._proxy=HuntDeerRankProxy:ins()
a:initLayout()
end
_B(_M,"initLayout",7020)
function refreshContent(a)
a._img_legion_head:setVisible(false)
a:removeHeadIcon()
local b=ccc3(0x1d,0xd7,0xfd)
local c=a._proxy:getType()
if c==1 then
local d=string.format(".s%s",a.data.server_id%10000)
a._lb_name:setText(a.data.uname..d)
b=ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality))
a._lb_score:setText(a.data.score)
a._lb_fighting:setText(a.data.fight_force)
a:addHeadIcon()
elseif c==2 then
local e=g.databaseManager.clanIconReader:getIconPathById(a.data["guild_icon"])
if e then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(e)
end
a._img_legion_head:setVisible(true)
a._lb_fighting:setText(a.data.fight_force_max)
a._lb_score:setText(a.data.score)
local f=0
if a.data["group_id"]and string.len(a.data["group_id"])>0 then
local h=string.sub(a.data["group_id"],5,-1)
if string.find(h,"_")then
local i=g.util:split(h,"_")
f=tonumber(i[1]..i[2])
else
f=tonumber(h)
end
end
local j=string.format(".s%s",f%10000)
a._lb_name:setText(a.data.guild_name..j)
end
a._lb_name:setColor(b)
end
_B(_M,"addHeadIcon",6269) end)
_R("game/modules/huntDeer/rank/HuntDeerRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_rankListRewardCell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_rank=a._panel:getUIByName("Label_rank")
g.util.addLabelStroke(a._lb_rank)
a._list_view=a._panel:getUIByName("ListView_rewards")
end
_B(_M,"setData",3008,"updateLayout",7681,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/huntDeer/report/HuntDeerReportCityCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",958,"ctor",775)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_reportCityCell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_city_name=a._panel:getUIByName("Label_cityname")
a._lb_member=a._panel:getUIByName("Label_num")
a._lb_score=a._panel:getUIByName("Label_attackNum")
a._lb_rank=a._panel:getUIByName("Label_rank")
g.util.addLabelStroke(a._lb_city_name)
g.util.addLabelStroke(a._lb_member)
g.util.addLabelStroke(a._lb_score)
g.util.addLabelStroke(a._lb_rank)
end
_B(_M,"setData",3007)
function updateCell(a)
if not a._data then
return
end
local b=a._data["city_id"]
local c=g.databaseManager.huntDeerCityReader:getRowById(b)
a._lb_city_name:setText(c["city_name"])
a._lb_member:setText(a._data["mem_num"])
a._lb_score:setText(a._data["occupy_num"])
if a._data["rank"]>=1 and a._data["rank"]<=3 then
a._lb_rank:setText(a._data["rank"])
else
a._lb_rank:setText(lang("armRecuit_9"))
end
end end)
_R("game/modules/huntDeer/report/HuntDeerReportMemberCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",958,"ctor",775)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_reportMemberCell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_name=a._panel:getUIByName("Label_player")
a._lb_status=a._panel:getUIByName("Label_state")
a._lb_fight=a._panel:getUIByName("Label_fight")
a._lb_city_name=a._panel:getUIByName("Label_city")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_status)
g.util.addLabelStroke(a._lb_fight)
g.util.addLabelStroke(a._lb_city_name)
end
_B(_M,"setData",3007)
function updateCell(a)
a._lb_name:setText(a._data["uname"])
if a._data.status==1 then
a._lb_status:setText(lang("friend_4"))
a._lb_status:setColor(ccc3(30,249,82))
else
a._lb_status:setText(lang("legion_offline"))
a._lb_status:setColor(ccc3(0xbe,0xbe,0xbe))
end
a._lb_fight:setText(a._data["fight_force"])
local b=a._data["city_id"]
local c=g.databaseManager.huntDeerCityReader:getRowById(b)
a._lb_city_name:setText(c["city_name"])
end end)
_R("game/modules/huntDeer/report/HuntDeerReportMyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HuntDeerReportProxy=_RM"huntDeer.report.HuntDeerReportProxy"
function dispose(a)
a._panel=nil
a._proxy=nil
super.dispose(a)
end
function ctor(a,b,...)a._proxy=HuntDeerReportProxy:ins()a:initLayout()end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_reportPersonalCell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_time=a._panel:getUIByName("Label_time")
g.util.addLabelStroke(a._lb_time)
end
_B(_M,"setData",3007)
function updateCell(a)
if a._lb_rich_des then
a._lb_rich_des:removeFromParentAndCleanup(true)
end
a._lb_rich_des=nil
if not a._data then
return
end
a._lb_time:setText(a:getTimeDes(a._data.time))
local b=a._proxy:getMyReportRichArray(a._data)
local c={}
for d,e in pairs(b)do
local f=e["txt"]
local h=e["color"]
local i={["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=f,["color"]=h,["fontSize"]=22,["isStroke"]=false}
table.insert(c,i)
end
a._lb_rich_des=g.richTextUtil:createRichTextFromTable(c,CCSize(850,70))
a._lb_rich_des:setAnchorPoint(ccp(0,1))
a._lb_rich_des:setPosition(ccp(10,60))
a._panel:addChild(a._lb_rich_des)
end
function getTimeDes(a,b)return string.format("%s",os.date("%Y-%m-%d- %H:%M",b))end end)
_R("game/modules/huntDeer/report/HuntDeerReportPanel",function(...) module(...,_SU"BasePanel",_PS)
HuntDeerReportProxy=_RM"huntDeer.report.HuntDeerReportProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HuntDeerReportCityCell=_RM"huntDeer.report.HuntDeerReportCityCell"
HuntDeerReportMemberCell=_RM"huntDeer.report.HuntDeerReportMemberCell"
HuntDeerReportMyCell=_RM"huntDeer.report.HuntDeerReportMyCell"
TabButtonList=_RU"TabButtonList"
_B(_M,"dispose",4236)
function ctor(a,b,c)
super.ctor(a)
a._type=c or 1
a._proxy=HuntDeerReportProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",1674)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_reportMain")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_city=a._panel:getUIByName("Button_city")
a._btn_member=a._panel:getUIByName("Button_member")
a._btn_personal=a._panel:getUIByName("Button_personal")
a._panel_info=a._panel:getUIByName("Panel_report")
a.tabButtons=TabButtonList:new()
local b={a._btn_city,a._btn_member,a._btn_personal}
local c={}
c[a._btn_city]=function()a:swithHanlder(1)end
c[a._btn_member]=function()a:swithHanlder(2)end
c[a._btn_personal]=function()a:swithHanlder(3)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a._lb_score=a._panel:getUIByName("Label_totalIntegral")
g.util.addLabelStroke(a._lb_score)
a._lb_join_member=a._panel:getUIByName("Label_memberNum")
g.util.addLabelStroke(a._lb_join_member)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_view=a._panel:getUIByName("ListView_enemy")
a._list_adapter:regUI(a._list_view,HuntDeerReportCityCell,60,0)
a._list_cell={HuntDeerReportCityCell,HuntDeerReportMemberCell,HuntDeerReportMyCell}
a._cell_hights={60,60,120}
a._list_des={{lang("ui_2633"),lang("ui_2634"),lang("ui_2635"),lang("ui_2636")},{lang("translate_1679"),lang("ui_2389"),lang("ui_22"),lang("translate_1680")}}
for d=1,4 do
a["_lb_des"..d]=a._panel:getUIByName("Label_lOutput"..d)
end
a._gaps={0,0,10}
end
function updateList(a)
local b={}
local c=0
local d=a._proxy:getDatatListByType(a._type)
if a._list_adapter then
a._list_adapter:dispose()
a._list_adapter=nil
end
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,a._list_cell[a._type],a._cell_hights[a._type],a._gaps[a._type])
if d then
a._list_adapter:resetData(d)
a._list_adapter:jumpToPercent(0)
else
a._proxy:sendGetInfoByType(a._type,function()
local b=a._proxy:getDatatListByType(a._type)
a._list_adapter:resetData(b)
a._list_adapter:jumpToPercent(0)
if a._type==1 then
a._lb_score:setText(a._proxy:getMyLegionScore())
a._lb_join_member:setText(a._proxy:getJoinNumber())
end
end)
end
if a._type==3 then
a._lb_des1:setVisible(false)
else
a._lb_des1:setVisible(true)
for e=1,4 do
a["_lb_des"..e]:setText(a._list_des[a._type][e])
end
end
if a._type==1 then
a._panel_info:setVisible(true)
else
a._panel_info:setVisible(false)
end
end
_B(_M,"swithHanlder",1236,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.huntDeerReportPanel end end)
_R("game/modules/huntDeer/report/HuntDeerReportProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
_city_list=nil
_member_list=nil
_my_report_list=nil
_my_legion_score=0
_join_num=0
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3,"essentialData",682,"parseData",36,"checkCurIsOpen",898,"getMyLegionScore",901)
function getJoinNumber(a)return a._join_num end
function getDatatListByType(a,b)
if b==1 then
return a._city_list
elseif b==2 then
return a._member_list
elseif b==3 then
return a._my_report_list
end
end
function sendGetCityList(a,b)
g.network:sendMsg(g.netConst.CS_HUNTDEER_GET_CITYREPORT,function(c,d)
a._city_list={}
a._join_num=0
for e,f in ipairs(c)do
a._join_num=a._join_num+f["mem_num"]
a._city_list[e]=f
end
if b then
b()
end
end,{})
a._city_list={}
if b then
b()
end
end
function initMemberList(a,b)
a._member_list={}
if not b then
return
end
local c=b
local d=function(a,b)
if a["status"]==b["status"]then
return a["fight_force"]>b["fight_force"]
else
return a["status"]<b["status"]
end
end
table.sort(c,d)
a._member_list=c
end
function sendGetMemberList(a,b)
g.network:sendMsg(g.netConst.CS_HUNTDEER_GET_MEMBERREPORT,function(c,d)
a:initMemberList(c)
if b then
b()
end
end,{})
end
function initReportList(a,b)
a._my_report_list={}
if not b then
return
end
local c=g.mainData.userdata.server_id
local d=g.mainData.userdata.pid
local e=function(a)
if c==a["a_server_id"]and d==a["a_pid"]then
return true
end
end
local f={}
for h,i in ipairs(b)do
local j={}
local k=e(i)
local l={}
local m=(tonumber(i["result"])==1)
local n=0
local o=0
local p=g.databaseManager.huntDeerNpcReader
if k then
local q=i["d_npc_id"]
if q then
l["uname"]=p:getRowById(q).rand_name
else
l["uname"]=i["d_uname"]
end
l["server_id"]=i["d_server_id"]
l["pid"]=i["d_pid"]
l["guild_name"]=i["d_guild_name"]
l["quality"]=i["d_quality"]
l["city_id"]=i["d_city_id"]
l["position"]=i["d_position"]
n=i["a_city_id"]
o=i["a_position"]
else
l["server_id"]=i["a_server_id"]
l["pid"]=i["a_pid"]
l["uname"]=i["a_uname"]
l["guild_name"]=i["a_guild_name"]
l["quality"]=i["a_quality"]
l["city_id"]=i["a_city_id"]
l["position"]=i["a_position"]
n=i["d_city_id"]
o=i["d_position"]
m=not m
end
if tonumber(l["server_id"])>0 and tonumber(l["pid"])>0 then
l["is_user"]=true
end
j["is_attack"]=k
j["enemy_info"]=l
j["result"]=m
j["my_city_id"]=n
j["my_position"]=o
j["time"]=i["time"]
table.insert(f,j)
end
a._my_report_list=f
end
function sendGetMyReprotList(a,b)
g.network:sendMsg(g.netConst.CS_HUNTDEER_GET_MYREPORT,function(c,d)
a:initReportList(c)
if b then
b()
end
end,{})
end
function sendGetInfoByType(a,b,c)
if b==1 then
a:sendGetCityList(c)
elseif b==2 then
a:sendGetMemberList(c)
elseif b==3 then
a:sendGetMyReprotList(c)
end
end
function getMyReportRichArray(a,b)
local c={}
local d=ccc3(0xFF,0xC8,0x5C)
local e=d
local f=""
if b["enemy_info"]["is_user"]then
local h=string.format(".s%s",b["enemy_info"].server_id%10000)
f=string.format("%s[%s]%s",b["enemy_info"]["uname"],b["enemy_info"]["guild_name"],h)
e=ccc3(g.qualityColourConst.getColourByQualityId(b["enemy_info"]["quality"]))
else
f=b["enemy_info"]["uname"]
end
local i=g.databaseManager.huntDeerCityReader:getRowById(b["my_city_id"])
local j=string.format(lang("translate_1681"),i["city_name"],b["my_position"])
local k=ccc3(g.qualityColourConst.getColourByQualityId(i["quality"]))
local l=g.databaseManager.huntDeerCityReader:getRowById(b["enemy_info"]["city_id"])
local m=string.format(lang("translate_1681"),l["city_name"],b["enemy_info"]["position"])
local n=ccc3(g.qualityColourConst.getColourByQualityId(l["quality"]))
local o={["txt"]=j,["color"]=k}
local p={["txt"]=lang("translate_1682"),["color"]=d}
local q={["txt"]=m,["color"]=n}
local r=b["result"]
if b["is_attack"]then
c[1]={["txt"]=lang("translate_1683"),["color"]=d}
c[2]={["txt"]=f,["color"]=e}
if r then
c[3]={["txt"]=lang("translate_1684"),["color"]=d}
c[4]=o
c[5]=p
c[6]=q
else
c[3]={["txt"]=lang("translate_1685"),["color"]=d}
end
else
c[1]={["txt"]=f,["color"]=e}
if r then
c[2]={["txt"]=lang("translate_1686"),["color"]=d}
else
c[2]={["txt"]=lang("translate_1687"),["color"]=d}
c[3]=o
c[4]=p
c[5]=q
end
end
return c
end
function clearData(a)
a._city_list=nil
a._member_list=nil
a._my_report_list=nil
end end)
_R("game/modules/huntDeer/task/HuntDeerTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HuntDeerConst=_RC"HuntDeerConst"
HuntDeerTaskProxy=_RM"huntDeer.task.HuntDeerTaskProxy"
TopKingIcon=_RM"topKing.item.TopKingIcon"
_B(_M,"dispose",2510,"removeItems",4689)
function ctor(a,b,...)a._proxy=HuntDeerTaskProxy:ins()a:initLayout()end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_taskCell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_progress=a._panel:getUIByName("Label_progress")
a._lb_progress_num=a._panel:getUIByName("Label_progress_num")
a._panel_icon=a._panel:getUIByName("Panel_position")
a._btn_gain=a._panel:getUIByName("Button_get")
a._img_have_gotten=a._panel:getUIByName("Image_gotten")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_progress)
g.util.addLabelStroke(a._lb_progress_num)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._lb_name:setText(a._data.name)
if a._data.icon and#a._data.icon>0 then
a:createIcon(a._data.icon[1])
end
a:dealRewards()
a:dataChange()
end
function dealRewards(a)
a:removeItems()
a._items={}
local b=0
local c=1
if a._data.point and a._data.point>0 then
local d=a:getRewardIcon(HuntDeerConst.JIFEN_ID,a._data.point)
a:addChild(d)
local e=160+c*125
d:setPosition(ccp(e,20))
table.insert(a._items,d)
c=c+1
end
for f,g in ipairs(a._data.rewards)do
local h=a:getRewardIcon(g)
a:addChild(h)
local i=160+c*125
h:setPosition(ccp(i,20))
c=c+1
table.insert(a._items,h)
end
end
function dataChange(a)
local b=a._data:getCompleteNum()
if a._data.target_num~=nil then
if b>a._data.target_num then
b=a._data.target_num
end
a._lb_progress_num:setText(string.format("(%d/",b))
a._lb_progress:setText(string.format("%d)",a._data.target_num))
else
a._lb_progress:setText(" ")
a._lb_progress_num:setText(" ")
end
a._btn_gain:setVisible(true)
a._img_have_gotten:setVisible(false)
if a._data.status==HuntDeerConst.STATUS_COMPLETE then
a._btn_gain:setVisible(false)
a._img_have_gotten:setVisible(true)
g.util:shader(a._panel,1,true)
else
g.util:shader(a._panel,0,true)
if b>=a._data.target_num then
g.util:shader(a._btn_gain,0,true)
a._btn_gain:setTouchEnabled(true)
else
g.util:shader(a._btn_gain,1,true)
a._btn_gain:setTouchEnabled(false)
end
end
end
_B(_M,"createIcon",7311,"getRewardIcon",7789,"completeCall",2,"getRewardHandler",2339,"createTabEvent",2625,"createTabSound",1945) end)
_R("game/modules/huntDeer/task/HuntDeerTaskDto",function(...) module(...,seeall("lib.Class"),_PS)
HuntDeerConst=_RC"HuntDeerConst"
_B(_M,"new",2030)
function ctor(a,b)
a.id=b
local c=g.databaseManager.huntDeerTaskReader:getRowById(b)
a.name=c.name
a.icon=c.icon
a.rewards=c.task_reward or{}
a.type=c.type
a.target_num=c.num or 0
a.status=HuntDeerConst.STATUS_START
super.ctor(a)
end
function getCompleteNum(a)
local b=0
if a.type==HuntDeerConst.TASK_TYPE_1 then
b=g.mainData.huntDeerData:getTodayAtkNum()
elseif a.type==HuntDeerConst.TASK_TYPE_2 then
b=g.mainData.huntDeerData:getTodayWinNum()
end
return b or 0
end
function updateStatus(a,b)
if b~=nil then
a.status=tonumber(b)
if a.status==HuntDeerConst.STATUS_COMPLETE then
a.complete_num=a.target_num
end
end
end
function resetTask(a)a.status=HuntDeerConst.STATUS_START a.complete_num=0 end end)
_R("game/modules/huntDeer/task/HuntDeerTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
HuntDeerTaskProxy=_RM"huntDeer.task.HuntDeerTaskProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HuntDeerTaskCell=_RM"huntDeer.task.HuntDeerTaskCell"
_B(_M,"dispose",4038)
function removeNoter(a)removeNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE,a.updateList,a)end
function ctor(a,b,c)
super.ctor(a)
a._proxy=HuntDeerTaskProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:setOutSideClose(true)
a:addNoter()
a:updateList()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_task")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._button_get_all=a._panel:getUIByName("Button_get_all")
a._lb_attac_time=a._panel:getUIByName("Label_integral")
g.util.addLabelStroke(a._lb_attac_time)
a._lb_num_des=a._panel:getUIByName("Label_integralDes")
a._lb_des=a._panel:getUIByName("Label_des2")
a._list_adapter=ListViewWithBaseCellAdapter:new()
local b=a._panel:getUIByName("ListView_reward")
a._list_adapter:regUI(b,HuntDeerTaskCell,135,5)
end
function updateList(a)
local b=a._proxy:getAllTasks()
local c=a._proxy:getTodayAttackTimes()
a._lb_attac_time:setText(c)
if a._list_adapter then
a._list_adapter:resetData(b)
a._list_adapter:jumpToPercent(0)
end
local d={lang("ui_509"),lang("translate_1002")}
local e={lang("translate_1003"),lang("translate_1004")}
a._lb_des:setText(e[1])
a._lb_num_des:setText(d[1])
a._button_get_all:setVisible(a._proxy:checkHasTaskReward())
end
function createEventTable(a)
local b={}
b["Button_get_all"]=function()a._proxy:getAllReward()end
return b
end
_B(_M,"createTabSound",1947)
function getName(a)return g.panelNameConst.huntDeerTaskPanel end end)
_R("game/modules/huntDeer/task/HuntDeerTaskProxy",function(...) module(...,_SC"BaseProxy",_PS)
HuntDeerConst=_RC"HuntDeerConst"
_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",2)
function _moduleRequestArgs(a)return{g.mainData.huntDeerTaskData}end
_B(_M,"essentialData",37,"parseData",36,"sortTaskFunc",6885)
function getAllTasks(a)
local b={}
local c=g.mainData.huntDeerTaskData:getAllTask()
for d,e in pairs(c)do
table.insert(b,e)
end
table.sort(b,a.sortTaskFunc)
return b
end
function getTodayAttackTimes(a)return g.mainData.huntDeerData:getTodayAtkNum()end
function getTodayWinNum(a)return g.mainData.huntDeerData:getTodayWinNum()end
_B(_M,"checkHasTaskReward",907)
function sendGetReward(a,b,c)
if b.status==HuntDeerConst.STATUS_COMPLETE then
g.alertSuspend:showAlert(lang("translate_1000"))
return
end
local d=b:getCompleteNum()
local e=b.target_num
if d<e then
g.alertSuspend:showAlert(lang("translate_1001"))
return
end
g.network:sendMsg(g.netConst.CS_HUNTDEER_GET_TASK_REWARD,function(a,d)
if a=="ok"then
g.mainData.huntDeerTaskData:taskCompleted(b.id)
g.rewardManager:addRewardsByFixTb(b.rewards,false)
if#b.rewards>0 then
g.rewardListInfoManager:showInfo(b.rewards)
end
sendNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE)
if c then
c()
end
end
end,{b.id})
end
function getAllReward(a)
g.network:sendMsg(g.netConst.CS_HUNTDEER_ONE_KEY_GET_TASK_REWARD,function(a,b)
if a=="ok"then
local c=g.mainData.huntDeerTaskData:getAllRewardDto()
local d=c.ids
local e=c.rewards
g.mainData.huntDeerTaskData:tasksCompleted(d)
g.rewardManager:addRewardsByFixTb(e,false)
if#e>0 then
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
end
sendNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE)
end
end,{})
end end)
_R("game/modules/huntDeer/trace/HuntDeerBuyTracePanel",function(...) module(...,_SU"BasePanel",_PS)
HuntDeerTraceProxy=_RM"huntDeer.trace.HuntDeerTraceProxy"
function ctor(a,b,c)
super.ctor(a)
a._proxy=HuntDeerTraceProxy:ins()
a._left_buy_num=a._proxy:getLeftCanBuyTraceTimes()
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
end
_B(_M,"initLayout",7718)
function updateBuyNum(a,b)
a._buy_num=b
if a._buy_num>a._left_buy_num then
a._buy_num=a._left_buy_num
end
if a._buy_num<0 then
a._buy_num=0
end
local c=0
local d=a._proxy:getBuyTraceTimes()
local e=d+1
local f=e+a._buy_num-1
for h=e,f do
c=c+a._proxy:getCostByTraceTimes(h)
end
a._all_cost=c
local i=g.mainData.userdata:getGoldRecharge()
if a._all_cost>i then
a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))
else
a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))
end
a._lb_num:setText(a._buy_num)
a._lb_cost:setText(a._all_cost)
end
function onButtonConfirm(a)
if a._buy_num>0 then
a._proxy:sendBuyTraceTimes(a._buy_num,a._all_cost,function()
a:close()
end)
end
end
_B(_M,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6926,"createTabSound",4876)
function getName(a)return g.panelNameConst.huntDeerBuyTracePanel end end)
_R("game/modules/huntDeer/trace/HuntDeerTracePanel",function(...) module(...,_SU"BasePanel",_PS)
HuntDeerTraceProxy=_RM"huntDeer.trace.HuntDeerTraceProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function dispose(a)
if a._heroSprite then
a._heroSprite:dispose()
a._heroSprite:removeFromParentAndCleanup(true)
end
a._heroSprite=nil
a._icons=nil
a:removeNoter()
a._proxy=nil
super.dispose(a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_HUNTDEER_BUY_TRACE_TIMES,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_HUNTDEER_BUY_TRACE_TIMES,a.updateTraceTimes,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=HuntDeerTraceProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
if a._proxy:getTraceEnemy()then
a:initLayout()
a:updateLayer()
a:addNoter()
a:setOutSideClose(true)
else
g.alertSuspend:showAlert(lang("translate_1670"))
a:close()
end
end
_B(_M,"showFinished",2)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_huntDeer_zhuijiling")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_level=a._panel:getUIByName("Label_lv")
a._lb_city=a._panel:getUIByName("Label_sever")
a._lb_trace=a._panel:getUIByName("Label_leftTimes")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_level)
g.util.addLabelStroke(a._lb_city)
g.util.addLabelStroke(a._lb_trace)
for b=1,5 do
a["_lb_hero"..b]=a._panel:getUIByName("Label_heroName"..b)
a["_img_icon"..b]=a._panel:getUIByName("Image_hero"..b)
g.util.addLabelStroke(a["_lb_hero"..b])
end
for c=1,2 do
a["_img_reward"..c]=a._panel:getUIByName("Image_rewardIcon"..c)
a["_lb_reward"..c]=a._panel:getUIByName("Label_reward"..c)
g.util.addLabelStroke(a["_lb_reward"..c])
end
a._lb_score=a._panel:getUIByName("Label_reward")
a._lb_fight=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a._panel:getUIByName("Panel_fighting"):addChild(a._lb_fight)
a._panel_hero=a._panel:getUIByName("Panel_heroPosition")
a._btn_trace=a._panel:getUIByName("Button_challenge")
a._btn_trace:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_quick=a._panel:getUIByName("Button_quick")
a._btn_quick:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._lb_quick_cost=a._panel:getUIByName("Label_gold")
g.util.addLabelStroke(a._lb_quick_cost)
end
function updateLayer(a)
a:updateHeroInfo()
a:updateRewardInfo()
a:updateTraceTimes()
end
function updateHeroInfo(a)
local b=a._proxy:getTraceEnemy()
a._lb_score:setText(b["score"])
if a._heroSprite then
a._heroSprite:dispose()
a._heroSprite:removeFromParentAndCleanup(true)
end
a._heroSprite=nil
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=a:getMotionId(b)
c.path="hero/"
a._heroSprite=g.actionDisplayManager:getActionSprite(c)
a._heroSprite:playArmature(g.fightConst.STAND_)
a._panel_hero:addNode(a._heroSprite)
a._heroSprite:setScale(0.9)
local d=string.format(".s%s",b.server_id%10000)
a._lb_name:setText(b.uname..d)
a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["quality"])))
a._lb_fight:setText(b.fight_force)
a._lb_level:setText("LV."..b.level)
local e=a._proxy:getTraceCityId()
local f=a._proxy:getTraceCityPosition()
local h=g.databaseManager.huntDeerCityReader:getRowById(e)
local i=h["city_name"]
a._lb_city:setText(string.format(lang("translate_1671"),i,f))
if a._icons then
for j,k in pairs(a._icons)do
k:removeFromParentAndCleanup(true)
end
a._icons=nil
end
a._icons={}
local l=b["formation"]
for m=1,5 do
local n=l[m]
if n then
local o=n.awake_rank>=g.mainData.userdata.currentConfig["awake_change_level"]
local p=n.htid
local q=g.databaseManager.heroReader:getRowById(p)
local r=nil
if o then
r=q.awake_head_pic
end
local s=BaseHeroIcon:new()
s:setHtid(p,100,r)
s:setTitleId(n.title_id)
s:refreshPlayerTitle()
a["_img_icon"..m]:addChild(s)
a._icons[m]=s
local t=n.evolve_level>1 and"+"..n.evolve_level or""
a["_lb_hero"..m]:setText(q.name..t)
a["_lb_hero"..m]:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,p))))
a["_img_icon"..m]:setVisible(true)
a["_lb_hero"..m]:setVisible(true)
else
a["_img_icon"..m]:setVisible(false)
a["_lb_hero"..m]:setVisible(false)
end
end
end
function updateRewardInfo(a)
local b=g.databaseManager.huntDeerConfigReader:getConfig()
local c=b["base_reward"]
for d=1,2 do
local e=a["_img_reward"..d]
local f=a["_lb_reward"..d]
local h=false
if c[d]then
local i=c[d]
h=true
local j=nil
local k=1
if i[1]==g.priceTypeConst.ITEM then
local l=g.itemFactory:getItemTypeByTid(i[2])
local m=g.itemFactory:getReadMap()[l]
local n=m:getRowById(i[2])
j=g.resPathConst.Icon..n.small_pic..".png"
k=0.3
else
j=g.priceIconFactory:getPriceIconPath(i[1])
end
if j then
e:loadTexture(j)
end
e:setScale(k)
f:setText(i[3])
end
e:setVisible(h)
f:setVisible(h)
end
a._lb_quick_cost:setText(b["quick_consum"])
end
function updateTraceTimes(a)
local b=a._proxy:getLeftTraceTimes()
a._lb_trace:setText(b)
if b>0 then
a._btn_trace:setTouchEnabled(true)
g.util:shader(a._btn_trace,0)
a._btn_quick:setTouchEnabled(true)
g.util:shader(a._btn_quick,0)
else
a._btn_trace:setTouchEnabled(false)
g.util:shader(a._btn_trace,1)
a._btn_quick:setTouchEnabled(false)
g.util:shader(a._btn_quick,1)
end
end
_B(_M,"getMotionId",6030)
function refreshHandler(a)
a._proxy:sendRefreshEnemy(function()
a:updateLayer()
end)
end
function quickChallengeHandler(a)
sendNotification(g.noteConst.NOTE_HUNTDEER_QUICK_TRACE)
a:close()
end
function buyTimesHandler(a)
local b=a._proxy:getLeftCanBuyTraceTimes()
if b>0 then
g.moduleManager.open(g.panelNameConst.huntDeerBuyTracePanel)
else
g.alertSuspend:showAlert(lang("arena_23"))
end
end
function quickHandler(a)
a._proxy:sendQuickAttack(function()
a:updateLayer()
end)
end
function createEventTable(a)
local b={}
b["Button_refresh"]=function()a:refreshHandler()end
b["Button_challenge"]=function()a:quickChallengeHandler()end
b["Button_plus"]=function()a:buyTimesHandler()end
b["Button_quick"]=function()a:quickHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_challenge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_plus"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quick"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.huntDeerTracePanel end end)
_R("game/modules/huntDeer/trace/HuntDeerTraceProxy",function(...) module(...,_SC"BaseProxy",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"_ins=nil
function ins(a)_ins=_ins or a:new()a._config=g.databaseManager.huntDeerConfigReader:getConfig()return _ins end
_B(_M,"ctor",223)
function _moduleRequestMethodName(a)if g.mainData.huntDeerData:getTraceEnemy()then return g.netConst.CS_HUNTDEER_GET_TRACEINFO else return g.netConst.CS_HUNTDEER_REFRESH_TRACE end end
_B(_M,"essentialData",682)
function parseData(a,b)g.mainData.huntDeerData:setTraceEnemy(b)end
_B(_M,"getTraceEnemy",905,"getTraceCityId",903,"getTraceCityPosition",904)
function getCostTraceTimes(a)return g.mainData.huntDeerData:getCostTraceTimes()end
function getBuyTraceTimes(a)return g.mainData.huntDeerData:getBuyTraceTimes()end
function getLeftTraceTimes(a)local b=a._config.free_num local c=a:getBuyTraceTimes()local d=a:getCostTraceTimes()return math.max(b+c-d,0)end
function getLeftCanBuyTraceTimes(a)local b=a._config.buy_num local c=a:getBuyTraceTimes()return math.max(b-c,0)end
function getCostByTraceTimes(a,b)local c=a._config.buy_cost local d for e,f in ipairs(c)do if b<=f[1]then return f[2]end d=f end return d[2]end
function sendBuyTraceTimes(a,b,c,d)local e={g.priceTypeConst.GOLD,0,c}if not g.costManager:isCostEnough(e,true)then return end g.network:sendMsg(g.netConst.CS_HUNTDEER_BUY_TRACE,function(a,c)g.costManager:spend(e)g.mainData.huntDeerData:addBuyTraceTimes(b)sendNotification(g.noteConst.NOTE_HUNTDEER_BUY_TRACE_TIMES)if d then d()end end,{b})end
function sendRefreshEnemy(a,b)local c=g.mainData.huntDeerData:getTraceRefreshTime()local d=g.timeManager:getServerTime()local e=a._config.refresh_time if c+e>=d then g.alertSuspend:showAlert(lang"translate_1672")return end g.network:sendMsg(g.netConst.CS_HUNTDEER_REFRESH_TRACE,function(c,d)a:parseData(c)if not a:getTraceEnemy()then g.alertSuspend:showAlert(lang"translate_1673")g.moduleManager.close(g.panelNameConst.huntDeerTracePanel)return end g.mainData.huntDeerData:setTraceRefreshTime(g.timeManager:getServerTime())if b then b()end end,{})end
function checkCanQuickAttack(a,b)local c=a:getTraceEnemy()if not c then if b then g.alertSuspend:showAlert(lang"translate_1674")end return false end local d=g.mainData.huntDeerData:checkIsInOpenTime()if not d then if b then g.alertSuspend:showAlert(lang"translate_1083")end return false end local e=g.mainData.huntDeerData:checkIsInStopTime()if e then if g.mainData.huntDeerData:checkNeedStopTime(c.city_id)then if b then g.alertSuspend:showAlert(lang"translate_1657")end return false end end local f=false local h=0 if h then if g.mainData.userdata.vip>=h then f=true end else f=true end if not f then if b then g.alertSuspend:showAlert(string.format(lang"translate_1675",h))end return false end local i=a._config.quick_consum if not g.costManager:isCostEnough({g.priceTypeConst.GOLD,0,i},b)then return false end local j=a:getLeftTraceTimes()if j<=0 then if b then g.alertSuspend:showAlert(lang"translate_1676")end return false end return true end
function sendQuickAttack(a,b)if not a:checkCanQuickAttack(true)then return end g.network:sendMsg(g.netConst.CS_HUNTDEER_QUICK_TRACE,function(c,d)local e=a._config.quick_consum g.costManager:spend{g.priceTypeConst.GOLD,0,e}local f=a:getTraceEnemy()a:parseData(c)local h=c.old_score local i={}g.mainData.huntDeerData:setTraceRefreshTime(g.timeManager:getServerTime())local j=a._config.base_reward i.trace_reward=j i.trace_score=h g.mainData.huntDeerData:addMyScore(h)g.mainData.huntDeerData:addCostTraceTimes(1)g.rewardManager:addRewardsByFixTb(j,false)g.mainData.huntDeerData:successAttack(1,true)i.battle_bg=a._config.battle_background i.result=true local k={myInfo={name=g.mainData.userdata.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc()},friendInfo={name=f.uname,quality=f.quality,fc=f.fight_force}}i.myFightData=k i.trace_reward=j i.trace_score=h i.call_back=b a:fightSuccess(i)end,{})end
function fightSuccess(a,b)local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_HUNT_DEER c.battleBg=b.battle_bg c.friend=b.myFightData c.trace_reward=b.trace_reward c.trace_score=b.trace_score c.isHideShowData=true c.hideReplay=true local d=b.call_back c.backCb=function()if not a:getTraceEnemy()then g.alertSuspend:showAlert(lang"translate_1673")g.moduleManager.close(g.panelNameConst.huntDeerTracePanel)return end if d then d()end g.moduleManager.close(g.panelNameConst.copySuccessPanel)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})end end)
