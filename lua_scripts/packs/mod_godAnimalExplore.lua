local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/godAnimalExplore/GodAnimalExploreChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
function ctor(a,b)
super.ctor(a,b)
a.proxy=GodAnimalExploreProxy:ins()
a.panel=g.baseJsonUI:new("UI_godAnimal_choose_detail")
a:addChild(a.panel)
a.iconBg=a.panel:getUIByName("Image_frame")
a.nameLab=a.panel:getUIByName("Label_name")
a.levelLab=a.panel:getUIByName("Label_level")
a.add=a.panel:getUIByName("Button_add")
a.additionLab=a.panel:getUIByName("Label_addition_num")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
if not b then
return
end
a.data=b
local d=b.dbItem
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
if b.progress_level>0 then
a.nameLab:setText(string.format("%s +%d",d.name,b.progress_level))
else
a.nameLab:setText(d.name)
end
a.levelLab:setText("LV."..b.reinforce_level)
local e=a.proxy:getAdditionByData(b)
a.additionLab:setText(e.."%")
a:addItemIcon(b)
end
_B(_M,"addItemIcon",7129,"iconSelected",5079)
function createEventTable(a)
local b={}
b["Button_add"]=function()
sendNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_SELECT,a.data)
end
return b
end
_B(_M,"createTabSound",1917,"clearData",222,"dispose",224) end)
_R("game/modules/godAnimalExplore/GodAnimalExploreChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GodAnimalExploreChooseItem=_RM"godAnimalExplore.GodAnimalExploreChooseItem"
_B(_M,"dispose",994,"clear",2240)
function removeNoter(a)
removeNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_SELECT,a)
end
function addNoter(a)
if not hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_SELECT,a)then
regNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_SELECT,a.receiveChooseNoter,a)
end
end
function receiveChooseNoter(a,b)
local c={god_animal_data=b.data,map_id=a.map_id,pos_id=a.pos_id}
sendNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE,c)
a:close()
end
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=GodAnimalExploreProxy:ins()
a.map_id=c.map_id
a.pos_id=c.pos_id
a:initPanel()
a:addNoter()
end
function initPanel(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_godAnimal_choose_animal")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=a.proxy:getSelectGodAnimalView()
a:sortGodAnimalBagData(b)
local c=a.panel:getUIByName("ListView_godAnimal")
local d=a.panel:getUIByName("Label_empty")
if#b==0 then
d:setVisible(true)
else
d:setVisible(false)
end
c:setDirection(1)
c:setTouchEnabled(true)
c:setBounceEnabled(true)
a.godAnimalLVA=ListViewWithBaseCellAdapter:new()
a.godAnimalLVA:regUI(c,GodAnimalExploreChooseItem,131,10,2,457,18)
a.godAnimalLVA:resetData(b)
end
_B(_M,"exceptGodAnimal",5137,"sortGodAnimalBagData",7526)
function getName(a)return g.panelNameConst.godAnimalExploreChoosePanel end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreEventCell",function(...) module(...,_SU"BaseListViewCell",_PS)
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
function ctor(a,b)
super.ctor(a,b)
a.proxy=GodAnimalExploreProxy:ins()
a.panel=g.baseJsonUI:new("UI_godAnimal_event_main")
a:addChild(a.panel)
a.map_bg=a.panel:getUIByName("Image_map_bg")
a.label_time=a.panel:getUIByName("Label_explain")
a.panel_godAnimal=a.panel:getUIByName("Panel_animal_place")
g.util.addLabelStroke(a.label_time,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
if not b then
return
end
a.data=b
local d=g.databaseManager.godAnimalExploreTaskReader:getRowById(a.data.difficulty)
local e=d.map_select[a.data.background+1]
a.map_bg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,"godanimal_bg/"..e))
a.map_bg:setContentSize(CCSize(645,330))
a:addGodArmArmatrueView()
a:setTime(a.data)
a:addTimer(a.data)
end
function setTime(a,b)
if not b then
return
end
local c=a.proxy:getUnitStateByMapIdAndPosId(b.map_id,b.pos_id)
if c==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_EXPLORING then
local d=g.timeManager:getServerTime()
local e=b.data.startTime
a.label_time:setText(lang("translate_2726")..g.timeUtil:getTimeStringBySecond(d-e))
else
a.label_time:setText(lang("ui_4414"))
a:removeTimer()
end
end
function addTimer(a,b)
a:removeTimer()
a.timer=g.timerManager:addTimer(1,function()
if a.setTime then
a:setTime(b)
end
end,nil,0)
end
_B(_M,"removeTimer",2579)
function addGodArmArmatrueView(a,b)
a:removeGodArmArmatrueView()
local c=a.proxy:getGodAnimalBaseInfoByMapIdAndPosId(a.data.map_id,a.data.pos_id)
local d=g.databaseManager.godAnimalInfoReader:getRowById(c.god_animal_db_id)["lh_id"]
local e=g.databaseManager.godAnimalInfoReader:getRowById(c.god_animal_db_id)["motion_id"]
a.godArmArmatrueView=GodAnimalArmatureView:new()
a.godArmArmatrueView:setScale(0.45)
a.panel_godAnimal:addChild(a.godArmArmatrueView)
if(d)then
a.godArmArmatrueView:addLihui(d)
else
a.godArmArmatrueView:addArmature(e)
end
end
_B(_M,"removeGodArmArmatrueView",3077,"createEventTable",533,"createTabSound",533,"clearData",222)
function dispose(a)
a:removeTimer()
a:removeGodArmArmatrueView()
super.dispose(a)
end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreEventPanel",function(...) module(...,_SU"BasePanel",_PS)
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
GodAnimalExploreEventCell=_RM"godAnimalExplore.GodAnimalExploreEventCell"
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"clear",221,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=GodAnimalExploreProxy:ins()
a.data=a.proxy:getEventGodAnimalsExploredInfo()
a:initPanel()
a:addNoter()
a:refreshPageView()
a:refreshRewardAndEvent()
a:setProgress()
a:addTimer()
g.uiEffectUtil:delayDoCallback(a,1,function()a:setMoveEnd()end)
end
function initPanel(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_godAnimal_explore_evnt")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_map=a.panel:getUIByName("ListView_map")
a.listView_reward=a.panel:getUIByName("ListView_reward")
a.listView_event_explain=a.panel:getUIByName("ListView_event_explain")
a.btn_left=a.panel:getUIByName("Button_left")
a.btn_right=a.panel:getUIByName("Button_right")
a.label_progress=a.panel:getUIByName("Label_progress")
a.image_word_bg=a.panel:getUIByName("Image_word_bg")
a.image_word_bg:setOpacity(160)
g.util.addLabelStroke(a.label_progress,ccc3(0x29,0x2a,0x11))
g.util.addLabelStroke(a.panel:getUIByName("Label_explain_reward"),ccc3(0x75,0x2c,0x15))
end
function initPageView(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.btn_left,a.btn_right,nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._listViewAdapter=ListViewWithPageNavigatorAdapter:new()
a._listViewAdapter:regInfo(a.listView_map,a._pageNavigator,1,GodAnimalExploreEventCell,645)
a._listViewAdapter:setTouchMovedEnabled(false)
end
_B(_M,"initRewardList",2)
function refreshPageView(a)a:initPageView()a._listViewAdapter:refreshData(a.data)end
function setProgress(a)
local b=a._listViewAdapter:getCurShowFirstIndex()
a.label_progress:setText("("..b.."/"..#a.data..")")
end
function setMoveEnd(a)
local function b()
a:refreshRewardAndEvent()
a:addTimer()
a:setProgress()
end
a._listViewAdapter:regCb(b,nil)
end
function refreshRewardAndEvent(a)
local b=a._listViewAdapter:getCurShowFirstIndex()
a.event_data=a.data[b].data.event
a:refreshReward()
a:refreshEvent()
end
function refreshReward(a)
a.listView_reward:removeAllItems()
a.init_now_reward_data=a.proxy:getNowRewardByEventAllData(a.event_data)
for b,c in ipairs(a.init_now_reward_data)do
local d=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,nil,nil,nil,true)
a.listView_reward:pushBackCustomItem(d)
end
a.listView_reward:refreshView()
a.listView_reward:jumpToRight()
end
function updateReward(a)
for b,c in ipairs(a.event_data)do
local d=g.timeManager:getServerTime()
if(not a.init_now_reward_data[b])and(d>=c[2])then
local e=c[3]
local f=g.databaseManager.godAnimalExploreRewardReader:getRowById(e).item_id_num
local h=g.priceIconFactory:createIconByTable(f[1],g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,nil,nil,nil,true)
a.listView_reward:pushBackCustomItem(h)
a.listView_reward:refreshView()
a.listView_reward:scrollToRight(0.5,false)
a.init_now_reward_data[b]=f[1]
end
end
end
function refreshEvent(a)
a.listView_event_explain:removeAllItems()
a.init_now_event_data=a.proxy:getNowEventTextByEventAllData(a.event_data)
for b,c in ipairs(a.init_now_event_data)do
a.listView_event_explain:pushBackCustomItem(a:createRichLabel(c,a.event_data[b]))
end
a.listView_event_explain:refreshView()
a.listView_event_explain:jumpToBottom()
end
function updateEvent(a)
for b,c in ipairs(a.event_data)do
local d=g.timeManager:getServerTime()
if(not a.init_now_event_data[b])and(d>=c[2])then
local e=c[1]
local f=g.databaseManager.godAnimalExploreEventReader:getRowById(e).event
a.listView_event_explain:pushBackCustomItem(a:createRichLabel(f,c))
a.listView_event_explain:refreshView()
a.listView_event_explain:scrollToBottom(0.5,false)
a.init_now_event_data[b]=f
end
end
end
function createRichLabel(a,b,c)
local d=os.date("*t",c[2])
local e=string.format("%02d:%02d:%02d",d.hour,d.min,d.sec)
local f=a._listViewAdapter:getCurShowFirstIndex()
local h=a.proxy:getGodAnimalBaseInfoByMapIdAndPosId(a.data[f].map_id,a.data[f].pos_id)
local i=g.databaseManager.godAnimalInfoReader:getRowById(h.god_animal_db_id).name
local j=a.proxy:getDifficultyNameByMapId(tonumber(a.data[f].map_id))
local k=c[3]
local l=g.databaseManager.godAnimalExploreRewardReader:getRowById(k).item_id_num[1]
local m=l[1]
local n=l[2]
local o=g.priceIconFactory:getPriceQualityByTypeAndID(m,n)or 1
local p=g.qualityColourConst.getColorStrByQid(o)
local q=g.priceIconFactory:getPriceNameByTypeAndID(m,n)
local r=l[3]
q=q.."x"..r
local s=g.richTextUtil:hypertextToTable(string.format(b,e,i,j,p,q))
local t={["fontSize"]=18,["color"]=ccc3(0xff,0xc8,0x5c)}
local u=g.richTextUtil:createRichTextFromTable(s,CCSize(620,100),t)
u:setVisible(false)
a.panel:addChild(u)
local v=u:getTextHeight()
u:removeFromParentAndCleanup(true)
local w=g.richTextUtil:createRichTextFromTable(s,CCSize(620,v),t)
w:setAnchorPoint(CCPoint(0,0))
return w
end
_B(_M,"addTimer",3804)
function onTimer(a)a:updateReward()a:updateEvent()end
_B(_M,"createTabSound",533,"createEventTable",533,"removePageView",2114,"removeTimer",2579)
function getName(a)return g.panelNameConst.godAnimalExploreEventPanel end
function dispose(a)
a:removeTimer()
a:removePageView()
a.listView_event_explain:removeAllItems()
a.listView_reward:removeAllItems()
super.dispose(a)
end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreMainPanel",function(...) module(...,_SU"BasePanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
GodAnimalExploreMapFour=_RM"godAnimalExplore.GodAnimalExploreMapFour"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ShopPageCell=_RM"shop.shopLink.ShopPageCell"
function ctor(a,b,c)
super.ctor(a)
a.proxy=GodAnimalExploreProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI("init")
a:refreshExploreRp()
a:checkIsBackOpen()
a:panelReady()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_godAnimal_explore_main")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a.pageview=a.layout:getUIByName("ListView_page")
a.Panel_bottom=a.layout:getUIByName("Panel_bottom")
a.Panel_bottom:setTouchEnabled(false)
a.label_explore_times=a.layout:getUIByName("Label_remain")
a.label_cost_inspire=a.layout:getUIByName("Label_cost_inspire")
a.label_refresh_cost=a.layout:getUIByName("Label_refresh_cost")
a.explore_rp=a.layout:getUIByName("Image_event_redpoint")
g.util.addLabelStroke(a.layout:getUIByName("Label_remainTitle"),ccc3(0x42,0x1f,0x1b))
g.util.addLabelStroke(a.layout:getUIByName("Label_reset_explain"),ccc3(0x42,0x1f,0x1b))
g.util.addLabelStroke(a.layout:getUIByName("Label_refresh_word"),ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.layout:getUIByName("Label_oldplayer"),ccc3(0x42,0x1f,0x1b))
g.util.addLabelStroke(a.label_refresh_cost,ccc3(0x9e,0x29,0x1b))
a:initBar()
end
function checkIsBackOpen(a)
a.layout:getUIByName("Label_oldplayer"):setVisible(false)
a.layout:getUIByName("Image_explain_bg_1"):setVisible(false)
if g.mainData.activityBackData:isBackOpen()then
a.layout:getUIByName("Label_oldplayer"):setVisible(true)
a.layout:getUIByName("Image_explain_bg_1"):setVisible(true)
end
end
function initBar(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a.layout:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN},nil,true)
end
function initPageView(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(nil,nil,nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._listViewAdapter=ListViewWithPageNavigatorAdapter:new()
a._listViewAdapter:regInfo(a.pageview,a._pageNavigator,1,GodAnimalExploreMapFour,895)
a._listViewAdapter:setTouchMovedEnabled(true)
end
function refreshUI(a,b)
a.label_cost_inspire:setText(g.databaseManager.godAnimalExploreReader:getRowById(1).inspire_price[1][1])
a:refreshLabelMapCost()
a:refreshMap(b)
a:refreshExploreTimes()
end
function refreshLabelMapCost(a)
local b=a.proxy:getInfo().va_map_buy
local c=b[1]
local d=g.databaseManager.godAnimalExploreReader:getRowById(1).refresh_times
if c>=d then
a.label_refresh_cost:setText(a.proxy:getCostRefreshMap())
return
end
a.label_refresh_cost:setText(lang("ui_3418"))
end
function refreshMap(a,b)
if b~="init"then
a:removePageView()
end
a:initPageView()
local c=g.mainData.godAnimalExploreData:getMapInfo()
a.page_info={}
local d=math.ceil(#c/4)
for e=1,d do
a.page_info[e]={}
end
for f,h in ipairs(c)do
local i=math.ceil(f/4)
table.insert(a.page_info[i],h)
end
a._listViewAdapter:refreshData(a.page_info)
end
function refreshExploreTimes(a)
a.label_explore_times:setText(g.mainData.godAnimalExploreData:getLastExploreTimes())
sendNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE_TIMES)
end
function refreshExploreAndBuyTimes(a)a:refreshExploreTimes()a:refreshLabelMapCost()end
_B(_M,"initTimer",2,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2)
function addNoter(a)
if not hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,a)then
regNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,a.refreshExploreRp,a)
end
g.mainData.godAnimalExploreData:bindSetter("info_changed",a.refreshExploreAndBuyTimes,a)
g.mainData.godAnimalExploreData:bindSetter("info_changed_by_explore_times",a.refreshExploreTimes,a)
g.mainData.godAnimalExploreData:bindSetter("map_fresh",a.refreshUI,a)
end
function removeNoter(a)
if hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,a)then
removeNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,a)
end
g.mainData.godAnimalExploreData:unbindSetter("info_changed",a)
g.mainData.godAnimalExploreData:unbindSetter("info_changed_by_explore_times",a)
g.mainData.godAnimalExploreData:unbindSetter("map_fresh",a)
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_embattle"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_event"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_shuoming"]=function()a:introduction()end
b["Button_add"]=function()a:addExploreTimes()end
b["Button_refresh"]=function()a:refreshMaps()end
b["Button_embattle"]=function()a:embattle()end
b["Button_event"]=function()a:goEvent()end
return b
end
function goEvent(a)
if g.util:getTblLen(a.proxy:getEventGodAnimalsExploredInfo())<=0 then
g.alertSuspend:showAlert(lang("translate_2719"))
return
end
g.moduleManager.open(g.panelNameConst.godAnimalExploreEventPanel)
end
function embattle(a)
local b=a._listViewAdapter:getCurShowFirstIndex()
g.moduleManager.open(g.panelNameConst.godAnimalExploreMapChoosePanel,a.page_info[b])
end
function addExploreTimes(a)a.proxy:addExploreTimes()end
function refreshMaps(a)
local function b(...)
a.proxy:refreshMaps()
end
if not a.proxy:canRefreshAllMap()then
g.alertSuspend:showAlert(lang("translate_2720"))
return
end
for c,d in pairs(a.proxy:getInfo().va_map)do
if d.difficulty>=4 and g.util:getTblLen(d.godAnimal)<=0 then
local e=a.proxy:getDifficultyNameByMapId(tonumber(c))
g.alertManager:showAlert(string.format(lang("translate_2721"),e),b,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
return
end
end
for f,h in pairs(a.proxy:getInfo().va_map)do
local i=false
for j,k in pairs(h.godAnimal)do
local l=a.proxy:getUnitStateByMapIdAndPosId(f,j)
if l==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_EXPLORING or l==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_CAN_GET then
i=true
end
end
if(not i)and h.inspire then
local m=a.proxy:getDifficultyNameByMapId(tonumber(f))
g.alertManager:showAlert(string.format(lang("translate_2722"),m),b,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
return
end
end
b()
end
_B(_M,"refreshExploreRp",1654)
function introduction(a)g.moduleManager.open(g.panelNameConst.introductionPanel,76)end
function getName(a)return g.panelNameConst.godAnimalExploreMainPanel end
_B(_M,"removePageView",2114)
function dispose(a)
a:removeTime()
a:removeNoter()
a:removeRes()
a:removePageView()
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
super.dispose(a)
end
_B(_M,"backPanel",1293) end)
_R("game/modules/godAnimalExplore/GodAnimalExploreMapChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
GodAnimalExploreMapChooseUnit=_RM"godAnimalExplore.GodAnimalExploreMapChooseUnit"
_B(_M,"dispose",224,"clear",221,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=GodAnimalExploreProxy:ins()
a.data=c
a:initPanel()
a:addNoter()
end
function initPanel(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_godAnimal_explore_choose")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
for b=1,4 do
a["image_finish_"..b]=a.panel:getUIByName("Image_finish_"..b)
a["panel_map_"..b]=a.panel:getUIByName("Panel_map"..b)
end
for c,d in pairs(a.data)do
local e=c%4
if e==0 then
e=4
end
local f=GodAnimalExploreMapChooseUnit:new({map_id=c,data=d})
a["panel_map_"..e]:addChild(f)
a["image_finish_"..e]:setVisible(d.inspire)
end
end
function createTabSound(a)
local b={}
for c=1,4 do
b["Panel_map"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function createEventTable(a)
local b={}
for c=1,4 do
b["Panel_map"..c]=function()a:mapClick(c)end
end
return b
end
function mapClick(a,b)
local c=nil
local d=nil
for e,f in pairs(a.data)do
local h=e%4
if h==0 then
h=4
end
if h==b then
c=e
d=f
end
end
if d.inspire then
g.alertSuspend:showAlert(lang("translate_2727"))
return
end
local i=false
for j=1,2 do
local k=a.proxy:getUnitStateByMapIdAndPosId(c,j)
if k~=g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_FINISH then
i=true
break
end
end
if not i then
g.alertSuspend:showAlert(lang("translate_2728"))
return
end
local l=g.databaseManager.godAnimalExploreReader:getRowById(1).inspire_price[1][1]
if g.mainData.userdata:getAllGold()<l then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
return
end
local function m(...)
a.proxy:csInspire(c,l)
a:close()
end
local n=a.proxy:getInfo().va_map[tostring(c)].godAnimal
if g.util:getTblLen(n)<=0 then
g.alertManager:showAlert(lang("translate_2729"),m,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)
return
end
m()
end
function getName(a)return g.panelNameConst.godAnimalExploreMapChoosePanel end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreMapChooseUnit",function(...) module(...,_SU"BaseUI",_PS)
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
_B(_M,"ctor",5328)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_godAnimal_map_first")
a:addChild(a.layout)
a._listView_item=a.layout:getUIByName("ListView_reward")
a._image_map_level=a.layout:getUIByName("Image_map_level")
a._image_map_bg=a.layout:getUIByName("Image_map_bg")
a._panel_godanimal_place1=a.layout:getUIByName("Panel_Godanimal_place1")
a._panel_godanimal_place2=a.layout:getUIByName("Panel_Godanimal_place2")
a._image_map_bg=a.layout:getUIByName("Image_map_bg")
a._panel_fire_effect=a.layout:getUIByName("Panel_fire_effect")
a._image_reward_bg=a.layout:getUIByName("Image_reward_bg")
a._image_reward_bg:setVisible(false)
end
function refreshUI(a)
local b=g.databaseManager.godAnimalExploreTaskReader:getRowById(a.data.difficulty)
local c=b.map_select[a.data.background+1]
a._image_map_bg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,"godanimal_bg/"..c))
a._image_map_bg:setContentSize(CCSize(430,220))
a._image_map_level:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"icon/"..b.name_picture))
a.layout:setScale(0.9)
end
_B(_M,"createInstance",239,"addNoter",2,"removeNoter",2,"loadRes",2,"removeRes",2,"dispose",1689) end)
_R("game/modules/godAnimalExplore/GodAnimalExploreMapFour",function(...) module(...,_SU"BaseListViewCell",_PS)
GodAnimalExploreMapUnit=_RM"godAnimalExplore.GodAnimalExploreMapUnit"
_B(_M,"ctor",980)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_godAnimal_map_main")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
for b=1,4 do
a["panel_map_"..b]=a.panel:getUIByName("Panel_map"..b)
end
end
_B(_M,"createTabSound",533,"createEventTable",533)
function setData(a,b,c)
super.setData(a,b)
a.data=b
for d,e in pairs(a.data)do
local f=d%4
if f==0 then
f=4
end
a["unit"..f]=GodAnimalExploreMapUnit:new({map_id=d,data=e})
a["panel_map_"..f]:addChild(a["unit"..f])
end
end
function removeUnit(a)
for b,c in pairs(a.data)do
local d=b%4
if d==0 then
d=4
end
if a["unit"..d]then
a["unit"..d]:dispose()
a["unit"..d]=nil
end
end
end
function dispose(a)a:removeUnit()super.dispose(a)end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreMapUnit",function(...) module(...,_SU"BaseUI",_PS)
ListItem=_RM"godAnimalExplore.GodAnimalExploreNormalRewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GodAnimalExploreMapUnitState=_RM"godAnimalExplore.GodAnimalExploreMapUnitState"
GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"
_B(_M,"ctor",5328)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_godAnimal_map_first")
a:addChild(a.layout)
a._listView_item=a.layout:getUIByName("ListView_reward")
a._image_map_level=a.layout:getUIByName("Image_map_level")
a._image_map_bg=a.layout:getUIByName("Image_map_bg")
a._panel_godanimal_place1=a.layout:getUIByName("Panel_Godanimal_place1")
a._panel_godanimal_place2=a.layout:getUIByName("Panel_Godanimal_place2")
a._image_map_bg=a.layout:getUIByName("Image_map_bg")
a._panel_fire_effect=a.layout:getUIByName("Panel_fire_effect")
a._panel_guwu_effect=a.layout:getUIByName("Panel_guwu_effect")
a._panel_guwu_effect:setScale(0.3)
a._listView_inspire=a.layout:getUIByName("ListView_inspire")
g.util.addLabelStroke(a.layout:getUIByName("Label_explain_reward"),ccc3(0x33,0x00,0x44))
a:initListView()
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_item,ListItem,50,0,0,50,0)
end
function refreshUI(a)
local b=g.databaseManager.godAnimalExploreTaskReader:getRowById(a.data.difficulty)
local c=b.map_select[a.data.background+1]
a._image_map_bg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,"godanimal_bg/"..c))
a._image_map_bg:setContentSize(CCSize(430,220))
a._image_map_level:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"icon/"..b.name_picture))
local d={}
local e=b.explore_reward
for f,h in ipairs(e)do
local i=g.databaseManager.godAnimalExploreRewardReader:getRowById(h).item_id_num
table.insert(d,i[1])
end
local j=a.proxy:getEventRewardPreviewByEventIdTab(b.event_id)
for k,l in ipairs(j)do
table.insert(d,l)
end
a._listViewAdapter:resetData(d)
for m=1,2 do
a["state"..m]=GodAnimalExploreMapUnitState:new({map_id=a.map_id,pos_id=m,data=a.data.godAnimal[tostring(m)]})
a["_panel_godanimal_place"..m]:addChild(a["state"..m])
end
a:inspire()
end
function inspire(a)
a:removeInpireEffect()
local b=a.proxy:getInspireStateByMapId(a.map_id)
if b then
a:addInpireEffect()
end
end
_B(_M,"createInstance",239)
function refreshInspireState(a,b)
local c=b.data.map_id
if c~=a.map_id then
return
end
a:inspire()
end
function addInpireEffect(a)
a.effect_inspire=g.uiEffectUtil:playArmature("shenshoumaoxianTX_bg",nil,ccp(0,0),0,a._listView_inspire,0)
a.effect_inspire_gu=g.uiEffectUtil:playArmature("jierigouhuoTX_jigu",nil,ccp(0,0),0,a._panel_guwu_effect,0)
end
function removeInpireEffect(a)
if a.effect_inspire then
a.effect_inspire:removeFromParentAndCleanup(true)
a.effect_inspire=nil
end
if a.effect_inspire_gu then
a.effect_inspire_gu:removeFromParentAndCleanup(true)
a.effect_inspire_gu=nil
end
end
function addNoter(a)
if not hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_INSPIRE,a)then
regNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_INSPIRE,a.refreshInspireState,a)
end
end
function removeNoter(a)
if hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_INSPIRE,a)then
removeNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_INSPIRE,a)
end
end
function loadRes(a)
g.assetManager:loadRes("common/jierigouhuoTX_jigu")
g.assetManager:loadRes("common/shenshoumaoxianTX_bg")
end
function removeRes(a)
g.assetManager:removeRes("common/jierigouhuoTX_jigu")
g.assetManager:removeRes("common/shenshoumaoxianTX_bg")
end
function removeState(a)
for b=1,2 do
if a["state"..b]then
a["state"..b]:dispose()
a["state"..b]=nil
end
end
end
function dispose(a)
a:removeState()
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a:removeRes()
a:removeInpireEffect()
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreMapUnitState",function(...) module(...,_SU"BaseUI",_PS)GodAnimalExploreProxy=_RM"godAnimalExplore.GodAnimalExploreProxy"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"
function ctor(a,b)super.ctor(a)a.map_id=b.map_id a.pos_id=b.pos_id a.data=b.data a.proxy=GodAnimalExploreProxy:ins()a:loadRes()a:initlayout()a:addNoter()a:refreshUI()end
function initlayout(a)a.layout=g.baseJsonUI:new"UI_godAnimal_explorable"a:addChild(a.layout)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:createTabSound())a.panel_godAnimal=a.layout:getUIByName"Panel_godanimal"a.panel_explorable=a.layout:getUIByName"Panel_explorable"a.panel_exploring=a.layout:getUIByName"Panel_exploring"a.panel_finish=a.layout:getUIByName"Panel_finish"a.panel_collection=a.layout:getUIByName"Panel_collection"a.label_time=a.layout:getUIByName"Label_time"g.util.addLabelStroke(a.label_time,ccc3(0x00,0x00,0x00))end
function refreshUI(a,b)a.panel_explorable:setVisible(false)a.panel_exploring:setVisible(false)a.panel_finish:setVisible(false)a.panel_collection:setVisible(false)a:refreshUnitState(b)end
function refreshUnitState(a,b)a:removeTimer()local c=a.proxy:getUnitStateByMapIdAndPosId(a.map_id,a.pos_id)if c==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_NOT_EXPLORE then a.panel_explorable:setVisible(true)a:removeGodArmArmatrueView()elseif c==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_EXPLORING then a.panel_exploring:setVisible(true)a:addGodArmArmatrueView(b)a:initTimer()a:addTimer()elseif c==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_CAN_GET then a.panel_collection:setVisible(true)a:addGodArmArmatrueView(b)elseif c==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_FINISH then a.panel_finish:setVisible(true)a:removeGodArmArmatrueView()end a:refreshRedpoint()end
function setTime(a)local b=a.proxy:getLeftExploreTimeByMapIdAndPosId(a.map_id,a.pos_id)if b<=0 then a:removeTimer()if a.exploreComplete then a:exploreComplete()end end end
function addTimer(a)a:removeTimer()a.timer=g.timerManager:addTimer(1,function()if a.setTime then a:setTime()end end,nil,0)end
_B(_M,"removeTimer",2579)
function initTimer(a)local b=a.proxy:getLeftExploreTimeByMapIdAndPosId(a.map_id,a.pos_id)a.label_time:setText(g.timeUtil:getTimeString(b))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end
function _lessTimerChangeFunc(a,b)local c=""return g.timeUtil:getTimeStringBySecond(b)end
function _lessTimerComplete(a)if a.removeTime then a:removeTime()end end
_B(_M,"removeTime",2120)
function exploreComplete(a)a.proxy:exploreCompleteByMapIdAndPosId(a.map_id,a.pos_id)a:refreshUI()end
function addGodArmArmatrueView(a,b)a:removeGodArmArmatrueView()local c=a.proxy:getGodAnimalBaseInfoByMapIdAndPosId(a.map_id,a.pos_id)local d=g.databaseManager.godAnimalInfoReader:getRowById(c.god_animal_db_id).lh_id local e=g.databaseManager.godAnimalInfoReader:getRowById(c.god_animal_db_id).motion_id a.godArmArmatrueView=GodAnimalArmatureView:new()a.godArmArmatrueView:setScale(.3)a.panel_godAnimal:addChild(a.godArmArmatrueView)local f=0 if b then f=.2 end g.util:performWithDelay(a.layout,function()if d then a.godArmArmatrueView:addLihui(d)else a.godArmArmatrueView:addArmature(e)end end,f)end
function cancelExplore(a)local function b(...)a.proxy:cancelExplore(a.map_id,a.pos_id,function(...)a:refreshUI()end)end local c=a.proxy:getDifficultyNameByMapId(a.map_id)local d=a.proxy:getGodAnimalBaseInfoByMapIdAndPosId(a.map_id,a.pos_id)local e=g.databaseManager.godAnimalInfoReader:getRowById(d.god_animal_db_id).name g.alertManager:showAlert(string.format(lang"translate_2725",c,e),b,lang"friend_18",nil,lang"ui_2568",lang"friend_20",true)end
function chooseGodAnimal(a)if g.mainData.godAnimalExploreData:getLastExploreTimes()<=0 then a.proxy:addExploreTimes()return end g.moduleManager.open(g.panelNameConst.godAnimalExploreChoosePanel,{map_id=a.map_id,pos_id=a.pos_id})end
function getReward(a)a.proxy:getReward(a.map_id,a.pos_id,function(...)a:refreshUI()end)end
function receiveChooseNoter(a,b)local c=b.data.map_id local d=b.data.pos_id local e=b.data.god_animal_data.id local f=b.data.god_animal_data.dbItem if c~=a.map_id or d~=a.pos_id then return end a.proxy:goExplore(e,c,d,function(...)AudioEngine.playEffectByID(1000011)a:exploreEffectBefore(f)a:refreshUI(true)a:exploreEffectAfter(f)end)end
function exploreEffectBefore(a,b)a:removeExploreEffectBefore()a.explore_effect_before=g.uiEffectUtil:playArmature("wenguanchuchangA_1",nil,ccp(0,0),0,a.panel_godAnimal,0)end
function exploreEffectAfter(a,b)a:removeExploreEffectAfter()a.explore_effect_after=g.uiEffectUtil:playArmature("wenguanchuchangA_2",nil,ccp(0,0),0,a.panel_godAnimal,0)end
function removeExploreEffectBefore(a)if a.explore_effect_before then a.explore_effect_before:removeFromParentAndCleanup(true)a.explore_effect_before=nil end end
function removeExploreEffectAfter(a)if a.explore_effect_after then a.explore_effect_after:removeFromParentAndCleanup(true)a.explore_effect_after=nil end end
function loadRes(a)g.assetManager:loadRes"MagicEffect/wenguanchuchangA_1"g.assetManager:loadRes"MagicEffect/wenguanchuchangA_2"end
function removeRes(a)g.assetManager:removeRes"MagicEffect/wenguanchuchangA_1"g.assetManager:removeRes"MagicEffect/wenguanchuchangA_2"end
function createTabSound(a)local b={}b.Panel_exploring=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_collection=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_start=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function createEventTable(a)local b={}b.Panel_exploring=function()a:cancelExplore()end b.Panel_collection=function()a:getReward()end b.Button_start=function()a:chooseGodAnimal()end return b end
function refreshRedpoint(a)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_GODANIMAL})sendNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP)end
_B(_M,"createInstance",239)
function addNoter(a)if not hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE,a)then regNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE,a.receiveChooseNoter,a)end end
function removeNoter(a)if hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE,a)then removeNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_EXPLORE,a)end end
_B(_M,"removeGodArmArmatrueView",3077)
function dispose(a)a:removeTimer()a:removeTime()a:removeExploreEffectBefore()a:removeExploreEffectAfter()a:removeGodArmArmatrueView()a:removeRes()a:removeNoter()super.dispose(a)end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreNormalRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",982,"initlayout",2)
function setData(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_1,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,nil,nil,nil,true)
a:addChild(a._icon)
if b.effect then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="touxiangkuang_up"
c.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.effectSprite:setScale(0.8)
a._icon:addNode(a.effectSprite)
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/godAnimalExplore/GodAnimalExploreProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.godAnimalExploreData}end
_B(_M,"_moduleRequestMethodName",310)
function parseData(a,b)g.mainData.godAnimalExploreData:parseData(b)end
function getData(a)return g.mainData.godAnimalExploreData:getData()end
function godAnimalExploreIsOpen(a)
return g.mainData.godAnimalExploreData:godAnimalExploreIsOpen()
end
function checkGodAnimalExploreRP(a)
return g.mainData.godAnimalExploreData:checkGodAnimalExploreRP()
end
function getInfo(a)return g.mainData.godAnimalExploreData:getInfo()end
function setInfo(a,b)g.mainData.godAnimalExploreData:setInfo(b)end
function getAllGodAnimalsData(a)
local b=g.mainData.bagData.bagItemsData["god_animal"]
local c={}
for d,e in pairs(b)do
table.insert(c,e)
end
for f,h in ipairs(g.mainData.heroFormationData:getAllGodAnimals())do
table.insert(c,h)
end
return c
end
function getAllGodAnimalsExploredInfo(a)
local b={}
for c,d in pairs(a:getInfo().va_map)do
if d.godAnimal then
for e,f in pairs(d.godAnimal)do
local g=false
for h,i in ipairs(b)do
if tonumber(i.map_id)==tonumber(c)and tonumber(i.pos_id)==tonumber(e)then
g=true
end
end
if not g then
table.insert(b,{
difficulty=d.difficulty,
background=d.background,
map_id=c,
pos_id=e,
data=f
})
end
end
end
end
return b
end
function getEventGodAnimalsExploredInfo(a)
local b={}
local c=a:getAllGodAnimalsExploredInfo()
for d,e in ipairs(c)do
local f=a:getUnitStateByMapIdAndPosId(e.map_id,e.pos_id)
if f~=g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_FINISH then
table.insert(b,e)
end
end
return b
end
function getSelectGodAnimalView(a)
local b={}
local c=a:getAllGodAnimalsExploredInfo()
for d,e in ipairs(a:getAllGodAnimalsData())do
local f=false
for g,h in ipairs(c)do
if e.id==h.data.id and h.data.rewareded==false then
f=true
end
end
if not f then
table.insert(b,e)
end
end
return b
end
function getGodAnimalInfoById(a,b)
for c,d in ipairs(a:getAllGodAnimalsData())do
if b==d.id then
return d
end
end
end
function getLeftExploreTimeByMapIdAndPosId(a,b,c)
local d=a:getInfo().va_map[tostring(b)].godAnimal[(tostring(c))]
return d.endTime-g.timeManager:getServerTime()
end
function getUnitStateByMapIdAndPosId(a,b,c)
local d=a:getInfo().va_map[tostring(b)].godAnimal[(tostring(c))]
if not d then
return g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_NOT_EXPLORE
end
if not d.finished then
return g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_EXPLORING
end
if d.finished==true and d.rewareded==false then
return g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_CAN_GET
end
if d.rewareded==true then
return g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_FINISH
end
end
function getGodAnimalBaseInfoByMapIdAndPosId(a,b,c)
local d=a:getInfo().va_map[tostring(b)].godAnimal[(tostring(c))]
return d
end
function exploreCompleteByMapIdAndPosId(a,b,c)
local d=a:getInfo()
d.flag_for_client=(not d.flag_for_client)and true or false
local e=d.va_map[tostring(b)].godAnimal[tostring(c)]
e.finished=true
a:setInfo(d)
end
function getDifficultyByMapId(a,b)return a:getInfo().va_map[tostring(b)].difficulty end
function getDifficultyNameByMapId(a,b)
return g.databaseManager.godAnimalExploreTaskReader:getRowById(a:getDifficultyByMapId(b)).name
end
function getAdditionByData(a,b)
local c=g.databaseManager.godAnimalExploreReader:getRowById(1)
local d=c.quality_num
local e=c.star_num
local f=c.level_num
local h=c.advanced_level
local i=b.dbItem.quality
local j=b.star_level
local k=b.reinforce_level
local l=b.progress_level
local m=0
for n,o in ipairs(d)do
local p=o[1]
local q=o[2]
local r=d[n+1]
if(not r)and i>=p or(r and i>=p and i<r[1])then
m=m+(q/10000*100)
break
end
end
for s,t in ipairs(e)do
local u=t[1]
local v=t[2]
local w=e[s+1]
if(not w)and j>=u or(w and j>=u and j<w[1])then
m=m+(v/10000*100)
break
end
end
for x,y in ipairs(f)do
local z=y[1]
local A=y[2]
local B=f[x+1]
if(not B)and k>=z or(B and k>=z and k<B[1])then
m=m+(A/10000*100)
break
end
end
for C,D in ipairs(h)do
local E=D[1]
local F=D[2]
local G=h[C+1]
if(not G)and l>=E or(G and l>=E and l<G[1])then
m=m+(F/10000*100)
break
end
end
return m
end
function getEventRewardPreviewByEventIdTab(a,b)
local c={}
local d={}
for e,f in ipairs(b)do
local h=g.databaseManager.godAnimalExploreEventReader:getRowById(f).event_reward
for i,j in ipairs(h)do
if not d[j]then
d[j]=true
end
end
end
for k,l in pairs(d)do
local m=g.databaseManager.godAnimalExploreRewardReader:getRowById(k).item_id_num
table.insert(c,m[1])
end
return c
end
function getEventRewardByMapId(a,b)
local c={}
local d=a:getInfo().va_map[tostring(b)]
for e,f in pairs(d)do
for h,i in pairs(f.event)do
local j=i[3]
local k=g.databaseManager.godAnimalExploreRewardReader:getRowById(j).item_id_num
table.insert(c,k[1])
end
end
local l={}
for m,n in ipairs(c)do
for o,p in ipairs(l)do
if p[1]==n[1]then
p[3]=p[3]+n[3]
else
table.insert(p,n)
end
end
end
return l
end
function addExploreTimes(a)
if g.mainData.godAnimalExploreData:getLastExploreBuyTimes()<=0 then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("translate_2075"),
tip2=lang("translate_2076"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
local c={}
c.maxTimes=g.mainData.godAnimalExploreData:getLastExploreBuyTimes()
c.getCostHandler=function(b)
local c=a:getInfo().va_adventure_buy[1]
local d=g.databaseManager.godAnimalExploreReader:getRowById(1).explore_num_price
local e={}
for f,h in ipairs(d)do
if c<h[1]then
table.insert(e,h)
end
end
local i=0
local j=#e-1
if b<=j then
for k=1,b do
i=i+e[k][2]
end
else
for l=1,j do
i=i+e[l][2]
end
for m=1,b-j do
i=i+e[#e][2]
end
end
return i
end
c.confirmHandler=function(b,c)
if g.mainData.userdata:getAllGold()<c then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
return
end
a:buyExploreTimes(b,c)
end
g.moduleManager.open(g.panelNameConst.godAnimalExploreQuickBuyPanel,c)
end
end
function refreshMaps(a)
local b=a:getInfo().va_map_buy
local c=b[1]
local d=g.databaseManager.godAnimalExploreReader:getRowById(1).refresh_times
if c>=d then
local e=a:getCostRefreshMap()
if g.mainData.userdata:getAllGold()<e then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
return
end
if not g.mainData.godAnimalExploreData.map_fresh_choose then
local f={
title=lang("friend_20"),
des=string.format(lang("translate_1710"),e),
choose=g.mainData.godAnimalExploreData.map_fresh_choose,
confirmFunc=function(b)
g.mainData.godAnimalExploreData.map_fresh_choose=b
a:csRefreshMaps(e)
end,
}
g.alertManager:showChooseAlert(f)
return
end
a:csRefreshMaps(e)
else
a:csRefreshMaps()
end
end
function getCostRefreshMap(a)
local b=a:getInfo().va_map_buy
local c=b[1]
local d=g.databaseManager.godAnimalExploreReader:getRowById(1).refresh_num_price
local e=g.databaseManager.godAnimalExploreReader:getRowById(1).refresh_times
local f=c+1-e
for h,i in ipairs(d)do
local j=i[1]
local k=i[2]
local l=d[h+1]
if not l then
return k
end
local m=l[1]
if f>=j and f<m then
return k
end
end
return 0
end
function getInspireStateByMapId(a,b)local c=a:getInfo().va_map[tostring(b)]return c.inspire end
function getNowEventInfoByAllData(a,b)
local c=g.timeManager:getServerTime()
local d={}
for e,f in ipairs(b)do
if c>=f[2]then
table.insert(d,f)
end
end
return d
end
function getNowRewardByEventAllData(a,b)
local c=a:getNowEventInfoByAllData(b)
local d={}
for e,f in ipairs(c)do
local h=f[3]
local i=g.databaseManager.godAnimalExploreRewardReader:getRowById(h).item_id_num
table.insert(d,i[1])
end
return d
end
function getNowEventTextByEventAllData(a,b)
local c=a:getNowEventInfoByAllData(b)
local d={}
for e,f in ipairs(c)do
local h=f[1]
local i=g.databaseManager.godAnimalExploreEventReader:getRowById(h).event
table.insert(d,i)
end
return d
end
function canRefreshAllMap(a)
for b,c in pairs(a:getInfo().va_map)do
local d=0
for e=1,2 do
local f=a:getUnitStateByMapIdAndPosId(b,e)
if f==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_NOT_EXPLORE or f==g.godAnimalExploreConst.GODANIMAL_EXPLORE_STATE_FINISH then
d=d+1
end
end
if d>=2 then
return true
end
end
return false
end
function csRefreshMaps(a,b)
g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_ADVENTURE_FLUSH_MAP,function(c,d)
if b then
g.mainData.userdata:delGoldRecharge(b)
g.alertSuspend:showAlert(lang("translate_2723"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
end
local e=a:getInfo()
e.va_map_buy[1]=e.va_map_buy[1]+1
e.va_map_buy[2]=g.timeManager:getServerTime()
local f=e.va_map
for h,i in pairs(c)do
f[tostring(i.mapId)].background=i.background
f[tostring(i.mapId)].difficulty=i.difficultId
f[tostring(i.mapId)].godAnimal={}
f[tostring(i.mapId)].inspire=false
end
a:setInfo(e)
g.mainData.godAnimalExploreData.map_fresh=(not g.mainData.godAnimalExploreData.map_fresh)and true or false
end,{})
end
function goExplore(a,b,c,d,e)
g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_ADVENTURE_ADVENTURE,function(f,h)
local i=a:getInfo()
i.va_adventure_buy[3]=i.va_adventure_buy[3]+1
local j={}
for k,l in pairs(i.va_map[tostring(c)].godAnimal)do
j[k]=l
end
local m={}
local n=g.databaseManager.godAnimalExploreReader:getRowById(1).explore_last
local o=a:getGodAnimalInfoById(b)
local p=g.timeManager:getServerTime()
m.event=f
m.finished=false
m.rewareded=false
m.id=b
m.god_animal_db_id=o.dbItem.id
m.progressLv=o.progress_level
m.quality=o.quality
m.reinforceLv=o.reinforce_level
m.starLv=o.star_level
m.startTime=p
m.endTime=p+n
j[tostring(d)]=m
i.va_map[tostring(c)].godAnimal=j
a:setInfo(i)
g.mainData.godAnimalExploreData.info_changed_by_explore_times=(not g.mainData.godAnimalExploreData.info_changed_by_explore_times)and true or false
e()
end,{b,c,d})
end
function cancelExplore(a,b,c,d)
g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_ADVENTURE_CANCEL_ADVENTURE,function(e,f)
local h=a:getInfo()
h.va_map[tostring(b)].godAnimal[tostring(c)]=nil
h.va_adventure_buy[3]=h.va_adventure_buy[3]-1
a:setInfo(h)
g.mainData.godAnimalExploreData.info_changed_by_explore_times=(not g.mainData.godAnimalExploreData.info_changed_by_explore_times)and true or false
d()
end,{b,c})
end
function getReward(a,b,c,d)
g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_ADVENTURE_GET_REWARD,function(e,f)
local h=e.reward
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
local i=a:getInfo()
i.va_map[tostring(b)].godAnimal[tostring(c)].rewareded=true
local j=0
for k,l in pairs(i.va_map[tostring(b)].godAnimal)do
if l.rewareded then
j=j+1
end
end
if j>=2 then
i.va_map[tostring(b)].inspire=false
end
local m=e.mapInfo
if m then
local n=i.va_map[tostring(m.mapId)]
n.background=m.background
n.difficulty=m.difficultyId
n.godAnimal={}
n.inspire=false
end
a:setInfo(i)
d()
sendNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_INSPIRE,{map_id=b})
if m then
g.mainData.godAnimalExploreData.map_fresh=(not g.mainData.godAnimalExploreData.map_fresh)and true or false
end
end,{b,c})
end
function buyExploreTimes(a,b,c)
g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_ADVENTURE_BUY_ADVENTURE_TIMES,function(d,e)
if d then
g.mainData.userdata:delGoldRecharge(c)
g.alertSuspend:showAlert(lang("qw_33"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
g.moduleManager.close(g.panelNameConst.godAnimalExploreQuickBuyPanel)
local f=a:getInfo()
f.va_adventure_buy[1]=f.va_adventure_buy[1]+b
a:setInfo(f)
g.mainData.godAnimalExploreData.info_changed_by_explore_times=(not g.mainData.godAnimalExploreData.info_changed_by_explore_times)and true or false
end
end,{b})
end
function csInspire(a,b,c)
g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_ADVENTURE_INSPIRE,function(d,e)
if d then
g.mainData.userdata:delGoldRecharge(c)
g.alertSuspend:showAlert(lang("translate_2724"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
local f=a:getInfo()
f.va_map[tostring(b)].inspire=true
a:setInfo(f)
sendNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_INSPIRE,{map_id=b})
end
end,{b})
end end)
_R("game/modules/godAnimalExplore/GodAnimalExploreQuickBuyPanel",function(...) module(...,_SU"BasePanel",_PS)PageNavigator=_RU"PageNavigatorUI"
_B(_M,"ctor",4811)
function init(a)
a.panel=g.baseJsonUI:new("UI_godAnimal_explore_quickbuy")
a:addWidget(a.panel)
a:initPanel()
a:initPanelData(1)
a:setOutSideClose(true)
end
function initPanel(a)
a.titleLab=a.panel:getUIByName("Label_title")
a.numLab=a.panel:getUIByName("Label_num")
a.reduceBtn=a.panel:getUIByName("Button_reduce")
a.reduceBtn10=a.panel:getUIByName("Button_reduce10")
a.addBtn=a.panel:getUIByName("Button_add")
a.addBtn10=a.panel:getUIByName("Button_add10")
a.costLab=a.panel:getUIByName("Label_cost")
a.buyBtn=a.panel:getUIByName("Button_buy")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
a.costPnl=a.panel:getUIByName("Panel_cost")
a.costLab=a.panel:getUIByName("Label_cost")
a.todayNumLab=a.panel:getUIByName("Label_today_num")
g.util.addLabelStroke(a.titleLab,ccc3(0x12,0x0b,0x06))
a.cancelBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.buyBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.pageNavigator=PageNavigator:new()
a.pageNavigator:regUI(a.reduceBtn,a.addBtn,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)
a:setBuyNum(b)
end
a.pageNavigator:addPageChangeCb(b)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initPanelData",2467)
function setBuyNum(a,b)
a.numLab:setText(b)
a.todayNumLab:setText(lang("ui_959")..(a.canBuyTimes-b)..lang("translate_440"))
a.tmpData.addNum=b
a.tmpData.cost=a.getCostHandler(b)
a.costLab:setText(a.tmpData.cost)
if a.tmpData.cost>g.mainData.userdata.gold then
a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.costLab:setColor(ccc3(0xff,0xff,0xff))
end
end
_B(_M,"createTabEvent",7710,"createTabSound",5112,"addTen",3436,"reduceTen",3437)
function getName(a)return g.panelNameConst.godAnimalExploreQuickBuyPanel end
_B(_M,"clear",221) end)
