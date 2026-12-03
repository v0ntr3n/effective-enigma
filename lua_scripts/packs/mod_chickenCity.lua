local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/chickenCity/ChickenCityAreaPanel",function(...) module(...,_SU"BasePanel",_PS)
PageNavigatorUI=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
ChickenCityAreaLittleCell=_RM"chickenCity.compnent.ChickenCityAreaLittleCell"
ChickenCityAreaBgItem=_RM"chickenCity.compnent.ChickenCityAreaBgItem"
ChickenCityHeroItem=_RM"chickenCity.compnent.ChickenCityHeroItem"
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
chickenCityConst=_RC"ChickenCityConst"
ChickenCityMapAccount=_RS"chickenCity.ChickenCityMapAccount"
_selectPage=nil
_areaDto=nil
_bgMap=nil
PAGE_SHOW_NUM=5
function getName(a)return g.panelNameConst.chickenCityAreaPanel end
function dispose(a)
if a._trrigeTimer then
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
end
a:_removeNote()
if a._listPageLittle then a._listPageLittle:dispose()end
a:_clearBgItem()
a:_clearHero()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CHICKENCITY_CHANGE_PAGE,a._changePageCb,a)
regNotification(g.noteConst.NOTE_CHICKENCITY_AREA_FRESH,a._freshDataView,a)
regNotification(g.noteConst.NOTE_CHICKENCITY_REWARD_TIME,a._rewardTimeHandler,a)
regNotification(g.noteConst.NOTE_CHICKENCITY_FORESHOW_TIME,a._freshDataView,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CHICKENCITY_CHANGE_PAGE,a)
removeNotification(g.noteConst.NOTE_CHICKENCITY_AREA_FRESH,a)
removeNotification(g.noteConst.NOTE_CHICKENCITY_REWARD_TIME,a)
removeNotification(g.noteConst.NOTE_CHICKENCITY_FORESHOW_TIME,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=ChickenCityProxy:ins()
a._areaDto=c.areaDto
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_in")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Button_left=a.panel:getUIByName("Button_left")
a.Button_right=a.panel:getUIByName("Button_right")
a.Button_right_little=a.panel:getUIByName("Button_right_little")
a.Button_left_little=a.panel:getUIByName("Button_left_little")
a.Button_arm=a.panel:getUIByName("Button_arm")
a.Button_me=a.panel:getUIByName("Button_me")
a.Label_name=a.panel:getUIByName("Label_name")
a.ListView_page=a.panel:getUIByName("ListView_page")
a._bgContainer=a.panel:getUIByName("Panel_bg")
a._heroContainer=a.panel:getUIByName("Panel_people")
a.Button_add=a.panel:getUIByName("Button_add")
a.Label_remain=a.panel:getUIByName("Label_remain")
a.Label_restore=a.panel:getUIByName("Label_restore")
a.Label_huifu=a.panel:getUIByName("Label_huifu")
a.Image_tips=a.panel:getUIByName("Image_tips")
a.Label_tips=a.panel:getUIByName("Label_tips")
a._pageNavigatorUI=PageNavigatorUI:new()
a._pageNavigatorUI:regUI(a.Button_left_little,a.Button_right_little,nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)
a._listPageLittle=ListViewWithPageNavigatorAdapter:new()
a._listPageLittle:regInfo(a.ListView_page,a._pageNavigatorUI,PAGE_SHOW_NUM,ChickenCityAreaLittleCell,80,0)
a._listPageLittle:resetMoveTime(0.3)
a._listPageLittle:setTouchEndSmoothMove(true)
end
function _reOpen(a)
a._selectPage=a._selectPage or 1
a._proxy:csGetAreaData(a._areaDto,a._selectPage,function()
a:_freshPanel()
end)
end
function showFinished(a)
a:_addNote()
a:_freshPanel()
a:_addTimeTriger()
end
function _freshPanel(a)
a.Label_name:setText(a._areaDto.record.name)
local b=nil
if a._proxy:getMapType()==ChickenCityMapAccount.MAP_TYPE_1 then
if g.mainData.chickenCityData:isOut()then
a.Button_me:setVisible(false)
else
a.Button_me:setVisible(true)
end
b=chickenCityConst.CHICKENCITY_AREA_TIPS[a._areaDto.areaState]
else
b=chickenCityConst.CHICKENCITY_OUTAREA_TIPS[a._areaDto.outAreaState]
a.Button_me:setVisible(true)
end
if b then
a.Image_tips:setVisible(true)
a.Label_tips:setText(b)
else
a.Image_tips:setVisible(false)
end
a:_freshBuffBox()
local c=a._areaDto:getPageListData()
a._maxPage=#c
a._listPageLittle:refreshData(c)
local d,e=g.mainData.chickenCityData:getPlayerAreaPos()
if a._areaDto.areaId==d then
a._selectPage=a._areaDto:getPageByPos(e)
end
a:_defaultSelectPage()
end
function _addTimeTriger(a)
if a._trrigeTimer then return end
local b=function()
a.Label_remain:setText(g.mainData.chickenCityData:getChallengeNum())
local b=g.mainData.chickenCityData:getRstoreLastFinishTime()-g.timeManager:getServerTime()
a.Label_restore:setText(g.timeUtil:getTimeStringLongTime(b,true))
if b>0 then
a.Label_restore:setVisible(true)
a.Label_huifu:setVisible(true)
a.Label_restore:setText(g.timeUtil:getTimeStringLongTime(b,true))
else
a.Label_restore:setVisible(false)
a.Label_huifu:setVisible(false)
end
end
b()
a._trrigeTimer=g.timerManager:addTimer(1,b,nil,0,nil,nil,0)
end
function _defaultSelectPage(a)
local b=a._selectPage or 1
a._selectPage=nil
a:_gotoTargetPage(b)
end
function _getBgRecord(a)
local b=a._areaDto.record.city_bg
local c=a._selectPage%#b
c=c==0 and#b or c
local d=b[c][2]
local e=g.databaseManager.chickenCityBgReader:getRowById(d)
return e
end
function _setBg(a)
local b=a:_getBgRecord()
if a._bgId and a._bgId==b.id then return end
a:_clearBgItem()
a._bgId=b.id
local c=g.databaseManager.backgroundReader:getInfoById(b.city_bg)
local d=g.databaseManager.backgroundReader:getIdArrById(b.city_bg)
a._bgMap={}
local e=0
if(g.layerManager.is_need_selfAdaptation_bg)then
local f=g.config.designSize
local h=f.width*g.layerManager.selfAdaptation_scaleX
e=(f.width-h)/2
end
lastX=e
e=math.abs(e)
local i=g.config.max_desigh_h
for j,k in ipairs(d)do
local l=ChickenCityAreaBgItem:new()
l:resetData(k)
l:setPosition(ccp(lastX,640-g.config.max_desigh_h))
a._bgContainer:addChild(l)
lastX=lastX+l:getWidth()
a._bgMap[#a._bgMap+1]=l
local m=l:getHeight()
if m>i then
i=m
end
end
a._width=lastX+e
a._height=i
end
function _freshHeroItem(a)
a:_clearHero()
a._heroItemMap=a._heroItemMap or{}
local b=a._areaDto:getHeroDataByPage(a._selectPage)
local c=a:_getBgRecord()
local d=c.people_loaction
for e,f in pairs(b)do
if not a._heroItemMap[e]then
a._heroItemMap[e]=ChickenCityHeroItem:new()
a._heroContainer:addChild(a._heroItemMap[e])
a._heroItemMap[e]:setPosition(ccp(d[e][1],d[e][2]))
end
a._heroItemMap[e]:resetData(f,e)
end
end
function _clearHero(a)
if a._heroItemMap then
for b,c in pairs(a._heroItemMap)do
c:dispose()
end
a._heroItemMap=nil
a._heroContainer:removeAllChildrenWithCleanup(true)
end
end
function _clearBgItem(a)
a._bgId=nil
if a._bgMap and next(a._bgMap)then
for b,c in pairs(a._bgMap)do
if c then c:dispose()end
end
a._bgMap=nil
end
end
function _btnMeHandler(a)
local b,c=g.mainData.chickenCityData:getPlayerAreaPos()
local d=a._areaDto:getPageByPos(c)
if a._areaDto.areaId==b then
if d==a._selectPage then
g.alertSuspend:showAlert(lang("translate_2294"))
return
end
a:_gotoTargetPage(d)
return
end
a._areaDto=a._proxy:getAreaDtoByAreaId(b)
a._selectPage=a._areaDto:getPageByPos(c)
a:_reOpen()
end
function _rewardTimeHandler(a)
if a._proxy:isFighting()then return end
a._proxy:checkAreaStateTips(a._areaDto)
end
function _changePageCb(a,b)
local c=b.data.pageIndex
if c==a._selectPage then return end
a._proxy:csGetAreaData(a._areaDto,c,function()
a._selectPage=c
a:_setBg()
a.Button_left:setVisible(not(a._selectPage==1))
a.Button_right:setVisible(not(a._selectPage==a._maxPage))
a:_freshHeroItem()
end)
end
function _gotoTargetPage(a,b)
a._listPageLittle:resetPage(b)
if a._areaDto.pageNum>PAGE_SHOW_NUM then
a._listPageLittle:selectedIndex(b,false)
else
a._listPageLittle:selectedIndex(b,true)
end
end
function _freshDataView(a)a:_freshHeroItem()a:_freshBuffBox()end
function _freshBuffBox(a)
if true then
a.Button_arm:setVisible(false)
return
end
if a._proxy:getMapType()==ChickenCityMapAccount.MAP_TYPE_2 then
a.Button_arm:setVisible(false)
return
end
if g.mainData.chickenCityData:isOut()then
a.Button_arm:setVisible(false)
return
end
local b,c=g.mainData.chickenCityData:getPlayerAreaPos()
if g.mainData.chickenCityData:isBuffAreaById(a._areaDto.areaId)and b==a._areaDto.areaId then
a.Button_arm:setVisible(true)
else
a.Button_arm:setVisible(false)
end
end
function _btnArmHandler(a)
a._proxy:csGetBuff(a._areaDto,function()
local b,c=g.mainData.chickenCityData:getPlayerAreaPos()
local d=a._heroItemMap[c]
if d then
d:freshBuff()
end
a:_freshBuffBox()
end)
end
function _btnAddHandler(a)a._proxy:csByChallengeNum()end
function _creatEventTb(a)
local b={}
b.Button_left=function()if not a._selectPage then return end a:_gotoTargetPage(a._selectPage-1)end
b.Button_right=function()if not a._selectPage then return end a:_gotoTargetPage(a._selectPage+1)end
b.Button_back=function()a:close()end
b.Button_arm=function()a:_btnArmHandler()end
b.Button_me=function()a:_btnMeHandler()end
b.Button_add=function()a:_btnAddHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_left=72
b.Button_right=72
b.Button_back=4
b.Button_arm=2
b.Button_me=2
b.Button_add=2
return b
end end)
_R("game/modules/chickenCity/ChickenCityHeroinfoPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeadIcon=_RU"headIcon.headIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
ChickenCityBuffCell=_RM"chickenCity.compnent.ChickenCityBuffCell"
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
chickenCityConst=_RC"ChickenCityConst"
function getName(a)return g.panelNameConst.chickenCityHeroinfoPanel end
function dispose(a)
if a._iconTb then
for b,c in pairs(a._iconTb)do
c:dispose()
end
end
if a._buffListView then
a._buffListView:dispose()
end
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=ChickenCityProxy:ins()
a._heroDto=c.heroDto
a._areaDto=c.areaDto
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_message")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Button_challenge=a.panel:getUIByName("Button_challenge")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_level=a.panel:getUIByName("Label_lv")
a.Label_server=a.panel:getUIByName("Label_sever")
a.LayoutHeroIcon=a.panel:getUIByName("Panel_heroPosition")
a.LayoutPower=a.panel:getUIByName("Panel_fighting")
a.Label_cost=a.panel:getUIByName("Label_point_cost")
a.Panel_group=a.panel:getUIByName("Panel_group")
a.ListView_arm=a.panel:getUIByName("ListView_arm")
a.checkBoxPass=a.panel:getUIByName("CheckBox_tiaoguo")
a.checkBoxPass:setSelectedState(g.mainData.configData:getConfig("chickencity_passFight")==1)
local function b(b,c)
if g.mainData.userdata.vip<g.databaseManager.chickenConfigReader:getDbByKey("pass_vip")then
g.alertSuspend:showAlert(lang("translate_2262"))
a.checkBoxPass:setSelectedState(false)
return
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
local d=a.checkBoxPass:getSelectedState()
local e=nil
if(d==true)then
e=1
else
e=0
end
g.mainData.configData:setConfig("chickencity_passFight",e)
a.checkBoxPass:setSelectedState(e==1)
end
a.checkBoxPass:addEventListenerCheckBox(b)
end
function showFinished(a)
if a._heroDto.isNpc then
a:_initPanel()
a:setOutSideClose(true)
return
end
a._proxy:csGetHeroInfo(a._heroDto,function()
a:_initPanel()
a:setOutSideClose(true)
end)
end
function _initPanel(a)
a:_initLayout()
a.Label_name:setText(a._heroDto.name)
if a._heroDto.isNpc then
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(1)))
else
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
end
a.powerNum=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.LayoutPower:addChild(a.powerNum)
a.powerNum:setText(a._heroDto.power)
a.Label_cost:setText(g.databaseManager.chickenConfigReader:getDbByKey("point_consume"))
if a._heroDto.isNpc then
a.Label_server:setVisible(false)
a.panel:getUIByName("Label_severDes"):setVisible(false)
a.Label_level:setVisible(false)
a.panel:getUIByName("Label_lvDes"):setVisible(false)
else
a.Label_server:setText(a._heroDto.serverId)
a.Label_level:setText(a._heroDto.level)
end
a._iconTb={}
a:_setBuffInfo()
a:_setBattleInfo()
if a._heroDto.isNpc then
local b={g.priceTypeConst.MONSTER,a._heroDto:getMainHeroId(),0}
local c=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_8,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
c:setPosition(ccp(-120/2,-120/2))
a.LayoutHeroIcon:addChild(c)
else
local d=120
local e=HeadIcon:new()
local f={}
f.utid=a._heroDto:getMainHeroId()
f.size=120
f.quality=g.databaseManager.heroReader:getRowById(f.utid).init_quality
f.fashionId=a._heroDto.dressId
e:setData(f)
a.LayoutHeroIcon:addChild(e)
table.insert(a._iconTb,e)
end
if a._heroDto.uid==g.mainData.userdata.uid and a._heroDto.serverId==g.mainData.userdata.server_id then
a.Panel_group:setVisible(false)
end
end
function _setBattleInfo(a)
local b=a._heroDto:getBattleDatas()
local c=1
for d,e in pairs(b)do
if e.id~=a._heroDto:getMainHeroId()then
local f=a.panel:getUIByName("Image_hero"..c)
f:setVisible(true)
local h
if a._heroDto.isNpc then
local i={g.priceTypeConst.MONSTER,e.id,0}
h=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
local j=g.databaseManager.monsterReader:getRowById(e.id)
a.panel:getUIByName("Label_heroName"..c):setText(j.name)
else
local k=g.databaseManager.heroReader:getRowById(e.id)
a.panel:getUIByName("Label_heroName"..c):setText(k.name.."+"..e.evolveLevel)
h=a:_createHeroIconByHtid(e)
table.insert(a._iconTb,h)
end
f:addChild(h)
c=c+1
end
end
for l=c,5 do
local m=a.panel:getUIByName("Image_hero"..l)
m:setVisible(false)
end
end
function _setBuffInfo(a)
local b,c=g.mainData.chickenCityData:getPlayerAreaPos()
if g.mainData.chickenCityData:isOut()or b~=a._heroDto.areaId then
a.ListView_arm:setVisible(false)
return
end
local d=a._proxy:getAreaDtoByAreaId(b)
local e=d:getPageByPos(a._heroDto.position)
local f=d:getPageByPos(c)
if e~=f then
a.ListView_arm:setVisible(false)
return
end
a._buffListView=ListViewWithBaseCellAdapter:new()
a._buffListView:regUI(a.ListView_arm,ChickenCityBuffCell,70,10,2,70,20)
local h=a._heroDto:getBuffData()
h=h or{}
local i={}
for j,k in pairs(h)do
table.insert(i,k)
end
a._buffListView:resetData(i)
end
function _createHeroIconByHtid(a,b,c)
c=c or 100
local d=BaseHeroIcon:new()
d:setHtid(b.id,c,a:_getHeadPicByHtid(b.id,b.dressId))
return d
end
_B(_M,"_getHeadPicByHtid",7180)
function _btnChallenge(a)a._proxy:csChallenge(a._heroDto,function()a:close()end)end
function _creatEventTb(a)
local b={}
b.Button_challenge=function()a:_btnChallenge()end
return b
end
_B(_M,"_creatEventSoundTb",1215) end)
_R("game/modules/chickenCity/ChickenCityPanel",function(...) module(...,_SU"BasePanel",_PS)
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
chickenCityConst=_RC"ChickenCityConst"
function getName(a)return g.panelNameConst.chickenCityPanel end
function getBgMusicId(a)return 120038 end
function dispose(a)
a:_removeNote()
if a._trrigeTimer then
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
end
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CHICKENCITY_ROUND_END,a._gameOveHandler,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CHICKENCITY_ROUND_END,a)end
function ctor(a)
super.ctor(a)
a._proxy=ChickenCityProxy:ins()
a:_initLayout()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_out")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Button_baoming=a.panel:getUIByName("Button_baoming")
a.Button_in=a.panel:getUIByName("Button_in")
a.Label_state=a.panel:getUIByName("Label_state")
a.Label_notice=a.panel:getUIByName("Label_notice")
a.label_time=a.panel:getUIByName("Label_time")
a.Button_yibaoming=a.panel:getUIByName("Button_yibaoming")
end
function showFinished(a)
a._proxy:checkDataAvialable(function()
a:_initPanel()
end)
end
function _initPanel(a)
local b,c=g.mainData.chickenCityData:isOpen()
local d=g.mainData.chickenCityData:isEnlist()
a.Label_state:setText(g.mainData.chickenCityData:getRoundDesc())
a.Label_notice:setText(g.mainData.chickenCityData:getRoundDesc())
if b then
a:_addTimeTriger()
a.panel:getUIByName("Panel_group"):setVisible(true)
if c==chickenCityConst.CHICKEN_PROGRESS_ENLISH then
a.Button_baoming:setVisible(not d)
a.Button_yibaoming:setVisible(d)
a.Button_in:setVisible(false)
else
a.Button_baoming:setVisible(false)
a.Button_yibaoming:setVisible(false)
a.Button_in:setVisible(true)
end
else
if c==chickenCityConst.CHICKEN_PROGRESS_REST then
a.panel:getUIByName("Panel_group"):setVisible(false)
a.Label_state:setText(lang("translate_2263"))
a.Label_notice:setText(lang("translate_2263"))
end
end
end
function _addTimeTriger(a)
if a._trrigeTimer then
return
end
local b=g.mainData.chickenCityData:getEnlistFinishTime()-g.timeManager:getServerTime()
a.label_time:setText(g.timeUtil:getTimeStringLongTime(b,true))
local c=function()
b=b-1
a.label_time:setText(g.timeUtil:getTimeStringLongTime(b,true))
end
local d=function()
local b=g.mainData.chickenCityData:isEnlist()
a.Button_baoming:setVisible(false)
a.Button_yibaoming:setVisible(false)
a.Button_in:setVisible(true)
a.label_time:setVisible(false)
a.panel:getUIByName("Label_time_title"):setVisible(false)
end
if b>0 then
a._trrigeTimer=g.timerManager:addTimer(1,c,d,b,nil,nil,0)
else
a.label_time:setVisible(false)
a.panel:getUIByName("Label_time_title"):setVisible(false)
end
end
function _baomingBtnHandler(a)
a._proxy:csRegister(function()
a:_initPanel()
end)
end
function _intoBtnHandler(a)
local b,c=g.mainData.chickenCityData:isOpen()
if not b then
g.alertSuspend:showAlert(lang("translate_2264")..c)
return
end
if c==chickenCityConst.CHICKEN_PROGRESS_ENLISH then
g.alertSuspend:showAlert(lang("translate_2265"))
return
end
if not g.mainData.chickenCityData:isEnlist()then
g.alertSuspend:showAlert(lang("translate_2266"))
return
end
g.moduleManager.open(g.sceneNameConst.chickenCityScene,nil,true)
a:close()
end
function _gameOveHandler(a)
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_CHICKEN_CITY)
a:close()
end
function _creatEventTb(a)
local b={}
b.Button_baoming=function()a:_baomingBtnHandler()end
b.Button_in=function()a:_intoBtnHandler()end
b.Button_back=function()a:close()end
b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,60)end
b.Button_shop=function()g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_SHOP,16)end
b.Button_integralReward=function()g.moduleManager.open(g.panelNameConst.chickenCityRewardPanel)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_baoming=2
b.Button_in=2
b.Button_back=4
b.Button_explain=2
b.Button_shop=2
b.Button_integralReward=2
return b
end end)
_R("game/modules/chickenCity/ChickenCityProxy",function(...) module(...,_SC"BaseProxy",_PS)
ChickenCityMapAccount=_RS"chickenCity.ChickenCityMapAccount"
FightProxy=require("game.battle.fight.FightProxy")
CopyAccountDto=_RS"copy.CopyAccountDto"
chickenCityConst=_RC"ChickenCityConst"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._fightProxy=FightProxy:ins()
a._rewardMap={}
end
function essentialData(a)return{g.mainData.chickenCityData}end
function getGameAreaData(a)return g.mainData.chickenCityData:getGameAreaMap()end
function getOutAreaData(a)return g.mainData.chickenCityData:getOutAreaMap()end
function setMapType(a,b)a._mapType=b end
function getMapType(a)return a._mapType end
function getRewardByType(a,b)
local c
if b==chickenCityConst.REWARD_TYPE_LUCKY then
c=a:_getOutRewardTb(2,b)
elseif b==chickenCityConst.REWARD_TYPE_HONOUR then
c=a:_getHonourRankRewardTb()
elseif b==chickenCityConst.REWARD_TYPE_LIFE then
c=a:_getLifeRewardTb()
elseif b==chickenCityConst.REWARD_TYPE_OUT then
c=a:_getOutRewardTb(1,b)
elseif b==chickenCityConst.REWARD_TYPE_LOSER then
c=a:_getLoserRewardTb()
end
a._rewardMap[b]=c or{}
return a._rewardMap[b]
end
function _getOutRewardTb(a,b,c)
local d=g.mainData.userdata.level
local e={}
local f=g.databaseManager.chickenBaseRewardReader:getAllIds()
for h,i in pairs(f)do
local j=g.databaseManager.chickenBaseRewardReader:getRowById(i)
Logger.showTrace("======淘汰奖励配置怎么回事呢 = %s",j)
if b==j.weight and j.level[1]<=d and d<=j.level[2]then
local k={}
k.record=j
k.title=j.state
k.rewards=j.reward_day
k.rewardType=c
table.insert(e,k)
end
end
return e
end
function _getHonourRankRewardTb(a)
local b=g.mainData.userdata.level
local c=g.databaseManager.chickenCityHonerReader:getAllIds()
local d={}
for e,f in pairs(c)do
local h=g.databaseManager.chickenCityHonerReader:getRowById(f)
Logger.showTrace("======奖励配置怎么回事呢 = %s",h)
if h.level[1]<=b and b<=h.level[2]then
local i={}
i.record=h
i.title=h.state
i.rewards=h.reward
i.rewardType=chickenCityConst.REWARD_TYPE_HONOUR
table.insert(d,i)
end
end
return d
end
function _getLifeRewardTb(a)
local b=g.mainData.userdata.level
local c=g.databaseManager.chickenRewardReader:getAllIds()
local d={}
for e,f in pairs(c)do
local h=g.databaseManager.chickenRewardReader:getRowById(f)
if h.level[1]<=b and b<=h.level[2]then
local i={}
i.record=h
i.title=h.state
i.rewards=h.reward_day
i.rewardType=chickenCityConst.REWARD_TYPE_LIFE
table.insert(d,i)
end
end
return d
end
function _getLoserRewardTb(a)
local b=g.mainData.userdata.level
local c=g.databaseManager.chickenLoserRewardReader:getAllIds()
local d={}
for e,f in pairs(c)do
local h=g.databaseManager.chickenLoserRewardReader:getRowById(f)
if h.level[1]<=b and b<=h.level[2]then
local i={}
i.record=h
i.title=h.state
i.rewards=h.reward_day
i.rewardType=chickenCityConst.REWARD_TYPE_LOSER
table.insert(d,i)
end
end
table.sort(d,function(a,b)
return a.record.gears>b.record.gears
end)
return d
end
function changePage(a,b)
sendNotification(g.noteConst.NOTE_CHICKENCITY_CHANGE_PAGE,{pageIndex=b})
end
function getAreaDtoByAreaId(a,b)
local c=a:getMapType()
local d=false
if c==ChickenCityMapAccount.MAP_TYPE_2 then
d=true
end
return g.mainData.chickenCityData:getAreaByAreaId(b,d)
end
function isPlayerByHeroDto(a,b)
if b.serverId==g.mainData.userdata.server_id and b.pid==g.mainData.userdata.pid then
return true
end
return false
end
function getTimeStateDesc(a)
local b,c=g.mainData.chickenCityData:isOpen()
if b and c~=chickenCityConst.CHICKEN_PROGRESS_ENLISH then
if g.mainData.chickenCityData:isRewarding()then
return lang("translate_2267"),g.mainData.chickenCityData:getNextForeshowStartTime()
else
if c==chickenCityConst.CHICKEN_PROGRESS_HONOURL then
return lang("translate_2268"),g.mainData.chickenCityData:getForeshowFinishTime()
elseif c==chickenCityConst.CHICKEN_PROGRESS_NORMAL then
local d=g.mainData.chickenCityData:getDayOfCruRound()
return lang("translate_2269")..d..lang("ui_4235"),g.mainData.chickenCityData:getForeshowFinishTime()
end
end
end
return lang("translate_2271"),0
end
function isAdjoinMyAreaById(a,b)
local c,d=g.mainData.chickenCityData:getPlayerAreaPos()
if c and b==c then return false end
local e=g.databaseManager.chickenCityReader:getRowById(c)
for f,h in pairs(e.border)do
if h==b then return true end
end
return false
end
function resetAreaHeroInfo(a,b,c)
local d,e=g.mainData.chickenCityData:isOpen()
if e==chickenCityConst.CHICKEN_PROGRESS_HONOURL then
b:resetHeroInfo(c,true)
else
b:resetHeroInfo(c,true)
end
end
function csEnterChickenCity(a)
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_ENTER,function(a,b)end,{})
end
function csExiteChickenCity(a)
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_EXITE,function(a,b)end,{})
end
function csRegister(a,b)
local c,d,e=g.mainData.chickenCityData:isOpen()
if not c then g.alertSuspend:showAlert(lang("translate_2272"))return end
if g.mainData.chickenCityData:isEnlist()then
g.alertSuspend:showAlert(lang("translate_2273"))
return
end
if d==chickenCityConst.CHICKEN_PROGRESS_ENLISH then
if e==chickenCityConst.CHICKEN_ENLISH_AUTO then
g.alertSuspend:showAlert(lang("translate_2274"))
return
end
else
g.alertSuspend:showAlert(lang("translate_2275"))
return
end
if d==chickenCityConst.CHICKEN_PROGRESS_ENLISH then
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_REGISTER,function(a,c)
g.alertSuspend:showAlert(lang("translate_2276"),nil,1)
g.mainData.chickenCityData:parseData(a)
if b then b()end
end,{})
else
g.alertSuspend:showAlert(lang("translate_2277"))
end
end
function csGetAreaData(a,b,c,d)
if a._mapType==ChickenCityMapAccount.MAP_TYPE_1 and b.areaState==chickenCityConst.AREA_STATE_HASOUT then
g.alertSuspend:showAlert(lang("translate_2278"))
if d then d(false)end
return
end
c=c or 1
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_GETAREAINFO,function(c,e)
Logger.showTrace("拉取区域数据 = %s = %s",c,e)
g.mainData.chickenCityData:freshNpcBuffData(c.special)
a:resetAreaHeroInfo(b,c.player)
if d then
d(true)
else
sendNotification(g.noteConst.NOTE_CHICKENCITY_AREA_FRESH)
end
end,{b.areaId,a._mapType,c})
end
function csGetHeroInfo(a,b,c)
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_GETDETAILINFO,function(a,d)
Logger.showTrace("=====拉取玩家信息 = %s",a)
b:setBattleInfo(a)
if c then c()end
end,{b.serverId,b.pid})
end
function csGetBuff(a,b,c)
local d,e=g.mainData.chickenCityData:getPlayerAreaPos()
if d~=b.areaId then
g.alertSuspend:showAlert(lang("translate_2279"))
return
end
if g.mainData.chickenCityData:isRewarding()then
g.alertSuspend:showAlert(lang("translate_2280"))
return
end
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_GETBUFF,function(a,d)
if a.result==true then
local f=a.buff
local h=b:getHeroDtoByPos(e)
h:addBuff({f})
g.mainData.chickenCityData:clearBuffArea(b.areaId)
else
g.mainData.chickenCityData:clearBuffArea(b.areaId)
g.alertSuspend:showAlert(lang("translate_2281"))
end
if c then c()end
end,{})
end
function csByChallengeNum(a,b)
local c=g.mainData.chickenCityData:getChallengeNum()or 0
local d=g.databaseManager.chickenConfigReader:getDbByKey("point")
if c>=d then
g.alertSuspend:showAlert(lang("translate_2282"))
return
end
local e=g.databaseManager.vipReader:getChickenCityBuyLimit(g.mainData.userdata.vip)
if g.mainData.chickenCityData:getHasBuyNum()>=e then
g.alertSuspend:showAlert(lang("translate_2283"))
return
end
local f=g.databaseManager.chickenConfigReader:getDbByKey("point_cost")
local h={}
h.price={g.priceTypeConst.GOLD,0,f}
h.limitMax=math.min(e-g.mainData.chickenCityData:getHasBuyNum(),d-c)
h.sureBtnCb=function(a)
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_BUYCHALLENGENUM,function(c,d)
g.mainData.chickenCityData:buyChallengeNumSucc(a)
local e=f*a
g.costManager:spend({g.priceTypeConst.GOLD,0,e})
if b then b()end
end,{a})
end
g.moduleManager.open(g.panelNameConst.alertBuyPointPanel,h)
end
function csUpdaeFmt(a)
local b=g.databaseManager.chickenConfigReader:getRowById(1).refresh_cd
local c=g.mainData.chickenCityData:getLastFreshBattleTime()
local d=g.timeManager:getServerTime()
if d-c<=b+1 then
g.alertSuspend:showAlert(lang("translate_2284"))
return
end
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_UPDATEFMT,function(a,b)
Logger.showTrace("====更新战力 = %s",a)
if a.result=="OK"then
g.alertSuspend:showAlert(lang("translate_2285"),nil,1)
g.mainData.chickenCityData:freshBattleSucc(a.update_fmt_time)
end
end,{count})
end
function csChallenge(a,b,c)
if a:isPlayerByHeroDto(b)then
g.alertSuspend:showAlert(lang("translate_2286"))
return
end
if g.mainData.chickenCityData:isOut()and a._mapType==ChickenCityMapAccount.MAP_TYPE_1 then
g.alertSuspend:showAlert(lang("translate_2287"))
return
end
local d=g.databaseManager.chickenConfigReader:getDbByKey("point_consume")
if g.mainData.chickenCityData:getChallengeNum()<d then
g.alertSuspend:showAlert(lang("translate_2289"))
return
end
g.network:sendMsg(g.netConst.CS_CHICKEN_CITY_CHALLENGE,function(e,f)
if e.result=="err"then
g.alertSuspend:showAlert(lang("translate_2290"))
return
elseif e.result=="errreward"then
g.alertSuspend:showAlert(lang("translate_2288"))
return
elseif e.result=="errpos"then
g.alertSuspend:showAlert(lang("translate_2291"))
g.moduleManager.close(g.panelNameConst.chickenCityHeroinfoPanel)
local h=false
if a._mapType==ChickenCityMapAccount.MAP_TYPE_2 then
h=true
end
local i=g.mainData.chickenCityData:getAreaByAreaId(b.areaId,h)
local j=i:getPageByPos(b.position)
a:csGetAreaData(i,j)
return
end
g.mainData.chickenCityData:alerChallengeNum(d*-1)
if c then c()end
if e.result==true then
g.mainData.chickenCityData:setPlayerAreaPos(b.areaId,b.position)
end
g.mainData.chickenCityData:freshNpcBuffData(e.special)
Logger.showTrace("===============敌方城池id = %s",b.areaId)
local k=g.mainData.chickenCityData:getAreaByAreaId(b.areaId,a:getMapType()==ChickenCityMapAccount.MAP_TYPE_2)
a:resetAreaHeroInfo(k,e.enemy)
if b.isNpc then
g.mainData.chickenCityData:delBuffByKeyAndId(b.areaId,b.position,e.buff)
end
sendNotification(g.noteConst.NOTE_CHICKENCITY_AREA_FRESH)
a:_onAttack(e,b)
end,{b.serverId or 0,b.pid or 0,b.areaId,b.position})
end
function _onAttack(a,b,c)
Logger.showTrace("===============获得的buff = %s",b.buff)
a._isFighting=true
local d=g.mainData.configData:getConfig("chickencity_passFight")==1
local e={enemyDto=c,buffs=b.buff}
local f=function(b)a:_fightOver(b,e)end
if d then
local h=b.result==true and 1 or 0
if h==1 then
e.backCb=function()
a._isFighting=false
g.moduleManager.close(g.panelNameConst.copySuccessPanel)
a:checkAreaStateTips(c,true)
end
else
e.backCb=function()
a._isFighting=false
g.moduleManager.close(g.panelNameConst.copyFailPanel)
a:checkAreaStateTips(c,true)
end
end
f(h)
else
e.backCb=function()
g.moduleManager.backScene()
a._isFighting=false
a:checkAreaStateTips(c,true)
end
local i={}
i.record=b.battle
i.battleBgs={28}
i.battleOperates={1}
i.isJump=true
i.enemyDto=c
i.endCallBack=f
g.battleManager:creatFight(g.fightConst.CHICKENCITY_COPY,i)
end
end
function _fightOver(a,b,c)
if b==1 then
a:fightSuccess(c)
elseif b==0 then
a:fightFailed(c)
end
end
function fightSuccess(a,b)
local c=b.enemyDto
g.mainData.chickenCityData:setPlayerAreaPos(c.areaId,c.position)
local d=CopyAccountDto:new()
d.type=CopyAccountDto.TYPE_CHICKENCITY_BATTLE
d.myInfo={name=g.mainData.userdata.uname,fc=g.mainData.userdata.fc}
d.friendInfo={name=c.name,fc=c.power}
d.backCb=b.backCb
local e={}
local f=b.buffs or{}
for h,i in pairs(f)do
local j=g.databaseManager.chickenCityArmReader:getRowById(i)
table.insert(e,{g.priceTypeConst.ITEM,j.arm_id,0})
end
d.drop=e
local k=g.mainData.configData:getConfig("chickencity_passFight")==1
d.isHideShowData=k
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=d})
end
function fightFailed(a,b)
local c=g.mainData.configData:getConfig("chickencity_passFight")==1
local d=CopyAccountDto:new()
d.type=CopyAccountDto.TYPE_COPY
d.backCb=b.backCb
d.isHideShowData=c
d.isHideReplay=c
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=d})
end
function isFighting(a)return a._isFighting end
function checkAreaStateTips(a,b,c)
if a._mapType==ChickenCityMapAccount.MAP_TYPE_2 then
return
end
if c==nil then c=true end
local d=nil
local e=nil
local f=false
if g.mainData.chickenCityData:isOut()then
if c then
d=lang("translate_2292")
end
else
if b.areaState==chickenCityConst.AREA_STATE_HASOUT then
if c then
d=lang("translate_2293")
end
end
end
if d then
e=function()
g.moduleManager.close(g.panelNameConst.chickenCityHeroinfoPanel)
g.moduleManager.close(g.panelNameConst.chickenCityAreaPanel)
end
g.alertManager:showConfirmAlert(lang("friend_20"),d,lang("friend_18"),e)
end
end end)
_R("game/modules/chickenCity/ChickenCityRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
chickenCityConst=_RC"ChickenCityConst"
ChickenCityRankCell=_RM"chickenCity.compnent.ChickenCityRankCell"
function getName(a)return g.panelNameConst.chickenCityRankPanel end
function getBgMusicId(a)return 120038 end
function dispose(a)
a._listView:dispose()
a:_removeHeroView()
a:_removeNote()
super.dispose(a)
end
_B(_M,"ctor",1756)
function _addNote(a)
regNotification(g.noteConst.NOTE_CHICKENCITY_NEWROUND_START,a._resTimeEndHandler,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CHICKENCITY_NEWROUND_START,a)end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_end")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_spine=a.panel:getUIByName("Panel_spine")
a.ListView_list=a.panel:getUIByName("ListView_list")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_list,ChickenCityRankCell,110,10,1,500,1)
a._listView:regCellSelectedCallBack(a._cellSelectedHandler,a)
local b=g.mainData.chickenCityData:getRankDataList()
a._listView:resetData(b)
a._listView:selectedIndex(1)
end
function _cellSelectedHandler(a,b)
a.Panel_spine:removeAllChildren()
a.spine=nil
if next(b)==nil then return end
a._heroDto=b
local c=a._heroDto:getLiHuiId()
a.spine=g.spineSpriteManager:getLihuiSprite(c)
a.Panel_spine:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:setScale(1.25)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
_B(_M,"_removeHeroView",4083)
function _resTimeEndHandler(a)
a:close()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_CHICKEN_CITY)
end
function _creatEventTb(a)
local b={}
b.Button_back=function()a:close()end
b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,60)end
b.Button_shop=function()g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_SHOP,16)end
b.Button_integralReward=function()g.moduleManager.open(g.panelNameConst.chickenCityRewardPanel)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_back=4
b.Button_explain=2
b.Button_shop=2
b.Button_integralReward=2
return b
end end)
_R("game/modules/chickenCity/ChickenCityRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
chickenCityConst=_RC"ChickenCityConst"
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
ChickenCityRewardCell=_RM"chickenCity.compnent.ChickenCityRewardCell"
ChickenCityHonourRankCell=_RM"chickenCity.compnent.ChickenCityHonourRankCell"
function getName(a)return g.panelNameConst.chickenCityRewardPanel end
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._proxy=ChickenCityProxy:ins()
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_reward")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Listview_show=a.panel:getUIByName("ListView_show")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.Listview_show,nil,200,0,1,90,0)
a._listView:regCellCreater(a._creatCell,a)
a._btnMap={}
a._btnMap[chickenCityConst.REWARD_TYPE_HONOUR]=a.panel:getUIByName("Button_title")
a._btnMap[chickenCityConst.REWARD_TYPE_LIFE]=a.panel:getUIByName("Button_head_reward")
a._btnMap[chickenCityConst.REWARD_TYPE_LUCKY]=a.panel:getUIByName("Button_reward")
a._btnMap[chickenCityConst.REWARD_TYPE_OUT]=a.panel:getUIByName("Button_rank")
a._btnMap[chickenCityConst.REWARD_TYPE_LOSER]=a.panel:getUIByName("Button_loser")
a:_btnClinkHandler(chickenCityConst.REWARD_TYPE_HONOUR)
end
function _creatCell(a)
local b
if a._selectType==chickenCityConst.REWARD_TYPE_LUCKY then
b=a._listView:getCellByCellTypeFromPool("chickenCity_reward")
else
b=a._listView:getCellByCellTypeFromPool("chickenCity_reward")
end
if b~=nil then
return b
end
if a._selectType==chickenCityConst.REWARD_TYPE_LUCKY then
b=ChickenCityRewardCell:new()
b:setCellType("chickenCity_reward")
else
b=ChickenCityRewardCell:new()
b:setCellType("chickenCity_reward")
end
return b
end
function _btnClinkHandler(a,b)
if a._selectType then
a._btnMap[a._selectType]:setBright(true)
a._btnMap[a._selectType]:setTouchEnabled(true)
end
a._selectType=b
a._btnMap[a._selectType]:setBright(false)
a._btnMap[a._selectType]:setTouchEnabled(false)
local c=a._proxy:getRewardByType(b)
Logger.showTrace("=========什么情况 = %s",b)
a._listView:resetData(c)
end
function _creatEventTb(a)
local b={}
b.Button_reward=function()a:_btnClinkHandler(chickenCityConst.REWARD_TYPE_LUCKY)end
b.Button_title=function()a:_btnClinkHandler(chickenCityConst.REWARD_TYPE_HONOUR)end
b.Button_head_reward=function()a:_btnClinkHandler(chickenCityConst.REWARD_TYPE_LIFE)end
b.Button_rank=function()a:_btnClinkHandler(chickenCityConst.REWARD_TYPE_OUT)end
b.Button_loser=function()a:_btnClinkHandler(chickenCityConst.REWARD_TYPE_LOSER)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_reward=5
b.Button_title=5
b.Button_head_reward=5
b.Button_rank=5
b.Button_loser=5
return b
end end)
_R("game/modules/chickenCity/ChickenCityScene",function(...) module(...,_SU"BaseScene",_PS)
TouchSprite=_RU"touchSprite.TouchSprite"
ChickenCityMap=_RM"chickenCity.compnent.ChickenCityMap"
ChickenCityMapAccount=_RS"chickenCity.ChickenCityMapAccount"
ChickenCityUI=_RM"chickenCity.compnent.ChickenCityUI"
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
MAP_SCALE_MAX=1
MAP_SCALE_MIN=0.488
MAP_SCALE_NORMAL=0.75
_scrollView=nil
_uiLayer=nil
_touchLayer=nil
_clickEventControllerLayer=nil
MAP_SCALE={
[ChickenCityMapAccount.MAP_TYPE_1]={min=0.488,max=1,normal=0.75},
[ChickenCityMapAccount.MAP_TYPE_2]={min=1,max=1,normal=1}
}
function getName(a)return g.sceneNameConst.chickenCityScene end
function dispose(a)
a:_removeNote()
a._proxy:csExiteChickenCity()
if a._clickEventControllerLayer then
a._clickEventControllerLayer:unregisterScriptTouchHandler()
a._clickEventControllerLayer=nil
end
a._sceneUI:dispose()
for b,c in pairs(a._scrollViewMap)do
c.mapCompnent:dispose()
end
a._proxy:setMapType()
a:_unLoadEffect()
super.ctor(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CHICKENCITY_FORESHOW_TIME,a._foreTimeHandler,a)
regNotification(g.noteConst.NOTE_CHICKENCITY_REWARD_TIME,a._foreTimeHandler,a)
regNotification(g.noteConst.NOTE_CHICKENCITY_ROUND_END,a._roundChickenFinishHandler,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CHICKENCITY_FORESHOW_TIME,a)
removeNotification(g.noteConst.NOTE_CHICKENCITY_REWARD_TIME,a)
removeNotification(g.noteConst.NOTE_CHICKENCITY_ROUND_END,a)
end
function _loadEffect(a)
g.assetManager:loadRes("common/chengchijiemianTX_wodeweizhi_down")
g.assetManager:loadRes("common/chengchijiemianTX_wodeweizhi_up")
g.assetManager:loadRes("copy/fubenjian")
end
function _unLoadEffect(a)
g.assetManager:removeRes("common/chengchijiemianTX_wodeweizhi_down")
g.assetManager:removeRes("common/chengchijiemianTX_wodeweizhi_up")
g.assetManager:removeRes("copy/fubenjian")
end
function ctor(a)super.ctor(a)a._proxy=ChickenCityProxy:ins()end
function enterShow(a)
super.enterShow(a)
a._proxy:csEnterChickenCity()
a:_loadEffect()
a:_initScene()
a:_addNote()
a:sceneReady()
end
function backScene(a)super.backScene(a)a:_setTouchEnabled(true)end
function hideScene(a)super.hideScene(a)a:_setTouchEnabled(false)end
function _setTouchEnabled(a,b)
if a._scrollViewMap then
for c,d in pairs(a._scrollViewMap)do
d.scrollView:setTouchEnabled(b)
end
end
a._clickEventControllerLayer:setTouchEnabled(b)
a._touchLayer:setTouchEnabled(b)
a._uiLayer:setTouchEnabled(b)
end
function _initScene(a)
a._scrollViewMap={}
a:_initLayer()
a:_initLayout()
end
function _initLayer(a)
a._clickEventControllerLayer=CCLayer:create()
a._touchLayer=CCLayer:create()
a._uiLayer=TouchGroup:create()
a:addChild(a._clickEventControllerLayer,5)
a:addChild(a._touchLayer,6)
a:addChild(a._uiLayer,7)
local b=a:getTouchPriority()
a._clickEventControllerLayer:setTouchEnabled(true)
a._clickEventControllerLayer:setContentSize(g.config.designSize)
a:_setClickEvent((b-5),a._clickEventControllerLayer)
SpriteTouchEvent.setTouchLayer(a._touchLayer,b-6)
a._uiLayer:setTouchPriority(b-7)
end
function _initLayout(a)
a:changeMapOtherType(ChickenCityMapAccount.MAP_TYPE_1)
a._sceneUI=ChickenCityUI:new(a)
a._uiLayer:addWidget(a._sceneUI)
end
function _gotoPlayerAreaPos(a)
local b,c=g.mainData.chickenCityData:getPlayerAreaPos()
local d=g.databaseManager.chickenCityReader:getRowById(b)
local e=ccp(d.image_loaction[1],d.image_loaction[2])
local f=a._cruScrollView:getContainer()
local h=a._cruScrollView:convertToNodeSpace(e)
local i=a._cruScrollView:getViewSize()
a._cruScrollView:setContentOffset(ccp(-h.x+i.width/2,-h.y+i.height/2))
end
function _setZoomSaleMin(a)
local b=a._proxy:getMapType()
local c=MAP_SCALE[b]
local d,e=c.min,c.max
local f=a._cruScrollView:getContainer()
f:setScale(d)
end
function _foreTimeHandler(a)
local b=a._proxy:getMapType()
a._scrollViewMap[b].mapCompnent:changeMapType(b)
end
function changeMapOtherType(a,b)
local c=a._proxy:getMapType()
if c==b then return end
if not a._scrollViewMap[b]then
a:_createScrollView(b)
end
local d=a._scrollViewMap[c]
if d then
d.scrollView:setVisible(false)
d.scrollView:setTouchEnabled(false)
d.mapCompnent:setAreaItemTouchEnable(false)
end
d=a._scrollViewMap[b]
d.scrollView:setVisible(true)
d.scrollView:setTouchEnabled(true)
d.mapCompnent:setAreaItemTouchEnable(true)
a._proxy:setMapType(b)
a._cruScrollView=d.scrollView
a:_setZoomSaleMin()
a:_gotoPlayerAreaPos()
end
_B(_M,"_roundChickenFinishHandler",531)
function _createScrollView(a,b)
a._scrollViewMap=a._scrollViewMap or{}
if a._scrollViewMap[b]then
return a._scrollViewMap[b]
end
a._scrollViewNum=a._scrollViewNum or 0
a._scrollViewNum=a._scrollViewNum+1
local c={}
c.scrollView=CCScrollView:create()
local d=(a._scrollViewNum-1)
a:addChild(c.scrollView,d+1)
local e=a:getTouchPriority()
c.scrollView:setTouchPriority(e-(d+1))
g.util:adapterNodePosition(c.scrollView,false)
local f=g.config.designSize
c.scrollView:setViewSize(CCSize(f.width,f.height))
c.mapCompnent=a:_getMapCompnentByType(b)
c.scrollView:setContainer(c.mapCompnent)
c.scrollView:setBounceable(false)
c.scrollView:setContentOffset(ccp(0,0))
if(g.layerManager.is_need_selfAdaptation_bg)then
local h=f.width*g.layerManager.selfAdaptation_scaleX
c.scrollView:setViewSize(CCSize(h,f.height))
c.scrollView:setPositionX((f.width-h)/2)
end
a._scrollViewMap[b]=c
return c
end
function _getMapCompnentByType(a,b)
local c=ChickenCityMapAccount:new()
c.mapType=b
local d
if b==ChickenCityMapAccount.MAP_TYPE_1 then
d=g.mainData.chickenCityData:getGameMapId()
c.areaDataMap=a._proxy:getGameAreaData()
elseif b==ChickenCityMapAccount.MAP_TYPE_2 then
d=g.mainData.chickenCityData:getOutMapId()
c.areaDataMap=a._proxy:getOutAreaData()
end
local e=g.databaseManager.chickenCityMapReader:getRowById(d)
c.mapPicUrlTb={string.format("jsonUI/publicSource/big/%s.jpg",e.map_inage[1]),
string.format("jsonUI/publicSource/big/%s.jpg",e.map_inage[2])
}
local f=ChickenCityMap:new(c)
return f
end
function _setClickEvent(a,b,c)
a._touchPointsMap={}
local function d(b,c)
local d=a._cruScrollView:getContainer()
if b=="began"then
return true
elseif b=="moved"then
for e=1,#c/3 do
a._touchPointsMap[c[e*3]]={c[e*3-2],c[e*3-1]}
end
if a:_getMapNum(a._touchPointsMap)==2 then
a._cruScrollView:setTouchEnabled(false)
a._touchLayer:setTouchEnabled(false)
if not(a._touchPointsMap[0]and a._touchPointsMap[1])then return end
local f,g,h,i=a._touchPointsMap[0][1],a._touchPointsMap[0][2],a._touchPointsMap[1][1],a._touchPointsMap[1][2]
_global_layer_p1=d:convertToNodeSpace(ccp(f,g))
_global_layer_p2=d:convertToNodeSpace(ccp(h,i))
_global_mlayer_p1=a._cruScrollView:convertToNodeSpace(ccp(f,g))
_global_mlayer_p2=a._cruScrollView:convertToNodeSpace(ccp(h,i))
if not a.firsttouch then
a.firsttouch=true
a.distance=ccpDistance(_global_layer_p1,_global_layer_p2)
end
local j=ccpMidpoint(_global_mlayer_p1,_global_mlayer_p2)
local k=ccpDistance(_global_layer_p1,_global_layer_p2)
a:setZoomScale(d:getScale()*k/a.distance,j)
elseif a:_getMapNum(a._touchPointsMap)==1 then
if a._touchPointsMap[0]then
if not a._oneTouch then
a._oneTouch=true
a._oldp=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])
end
local l=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])
if ccpDistance(l,a._oldp)>20 then
a._touchLayer:setTouchEnabled(false)
end
else
a._touchLayer:setTouchEnabled(false)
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
a._cruScrollView:setTouchEnabled(true)
a._touchLayer:setTouchEnabled(true)
a.firsttouch=false
a.distance=0
a._oldp=nil
a._oneTouch=false
end
end
end
c:registerScriptTouchHandler(d,true,b,false)
c:setTouchPriority(b)
end
_B(_M,"_getMapNum",3631)
function setZoomScale(a,b,c)
local d=a._proxy:getMapType()
local e=MAP_SCALE[d]
local f,g=e.min,e.max
local h=a._cruScrollView:getContainer()
if not(h:getScale()==b)then
local i,j,k
k=c
i=h:convertToNodeSpace(k)
if b>=f and b<=g then
h:setScale(b)
end
j=h:convertToWorldSpace(i);
local l=ccpSub(k,j);
local m=ccpAdd(ccp(h:getPositionX(),h:getPositionY()),l)
a._cruScrollView:setContentOffset(ccpAdd(ccp(h:getPositionX(),h:getPositionY()),l))
end
end end)
_R("game/modules/chickenCity/compnent/ChickenAreaItem",function(...) module(...,_SU"BaseUI",_PS)
TouchSprite=_RU"touchSprite.TouchSprite"
DZJShader=require("game.battle.fight.shaders")
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
chickenCityConst=_RC"ChickenCityConst"
ChickenCityMapAccount=_RS"chickenCity.ChickenCityMapAccount"
_areaDto=nil
_areaMask=nil
_isTouchEnabled=nil
_B(_M,"createInstance",198,"dispose",972)
function _addNote(a)
g.mainData.chickenCityData:bindSetter("_areaId",a._myAreaChangeHandler,a)
end
function _removeNote(a)g.mainData.chickenCityData:unbindSetter("_areaId",a)end
function ctor(a,b)
super.ctor(a)
a._proxy=ChickenCityProxy:ins()
a._mapType=b.mapType
a._areaDto=b.areaDto
a._isTouchEnabled=true
a:_initLayout()
a:_setItem()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_city_cell")
a:addChild(a.panel,12)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.LabelCityName=a.panel:getUIByName("Label_city_name")
a.Panel_city=a.panel:getUIByName("Panel_city")
a.Panel_up=a.panel:getUIByName("Panel_up")
a.Panel_down=a.panel:getUIByName("Panel_down")
a.Panel_fight=a.panel:getUIByName("Panel_fight")
a.Image_danger=a.panel:getUIByName("Image_danger")
a.Image_lucky=a.panel:getUIByName("Image_lucky")
g.util.addLabelStroke(a.LabelCityName,ccc3(0,0,0))
end
function _setItem(a)
a.LabelCityName:setText(a._areaDto.record.name)
a.LabelCityName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._areaDto.record.city_quality)))
local b=string.format("gameImage/chicken_city/%s.png",a._areaDto.record.city_icon)
a.touchSprite=TouchSprite:new({creater=function()return CCSprite:create(b)end})
a.Panel_city:addNode(a.touchSprite)
a:_addCityIconTouchEvent(a.touchSprite)
local c=string.format("gameImage/chicken_city/%s.png",a._areaDto.record.image)
a.ImageMask=CCSprite:create(c)
a.ImageMask:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_ChangeColorShader_frag)
a.ImageMask:setAnchorPoint(ccp(0.5,0.5))
a:addChild(a.ImageMask,11)
c=string.format("gameImage/chicken_city/%s.png",a._areaDto.record.image_black)
a.blackMask=CCSprite:create(c)
a.blackMask:setAnchorPoint(ccp(0.5,0.5))
a:addChild(a.blackMask,13)
c=string.format("gameImage/chicken_city/%s.png",a._areaDto.record.image_line)
a.lineMask=CCSprite:create(c)
a.lineMask:setAnchorPoint(ccp(0.5,0.5))
a:addChild(a.lineMask,10)
a:_myAreaChangeHandler()
end
function setMaskPosition(a)
local b=a:convertToNodeSpace(ccp(a._areaDto.record.image_loaction[1],a._areaDto.record.image_loaction[2]))
a.ImageMask:setPosition(b)
a.blackMask:setPosition(b)
a.lineMask:setPosition(b)
end
function freshStateByMapType(a,b)
a._mapType=b
a.Image_danger:setVisible(false)
a.blackMask:setVisible(false)
a.ImageMask:setVisible(false)
a.Image_lucky:setVisible(false)
a.lineMask:setVisible(false)
local c=false
if a._mapType==ChickenCityMapAccount.MAP_TYPE_1 then
a.lineMask:setVisible(true)
if a._areaDto.areaState==chickenCityConst.AREA_STATE_HASOUT then
a.blackMask:setVisible(true)
else
a.ImageMask:setOpacity(255*0.6)
if a._areaDto.areaState==chickenCityConst.AREA_STATE_WILLOUT then
a.Image_danger:setVisible(true)
c=true
elseif a._areaDto.areaState==chickenCityConst.AREA_STATE_REWARD then
a.Image_lucky:setVisible(true)
end
a.ImageMask:setVisible(true)
a.ImageMask:setColor(chickenCityConst.MAP_BG_CLCOR[a._areaDto.areaState])
end
if c then
a:_maskAct()
else
a._isAct=false
a.ImageMask:stopAllActions()
end
elseif a._mapType==ChickenCityMapAccount.MAP_TYPE_2 then
a._isAct=false
a.ImageMask:stopAllActions()
end
a:_myAreaChangeHandler()
end
function _myAreaChangeHandler(a)a:_freshAdjoinArmature()a:_freshMyAreaArmature()end
function _freshAdjoinArmature(a)
if a._proxy:isAdjoinMyAreaById(a._areaDto.areaId)then
if a._mapType==ChickenCityMapAccount.MAP_TYPE_1 and a._areaDto.areaState~=chickenCityConst.AREA_STATE_HASOUT and not g.mainData.chickenCityData:isOut()then
if a._afjionArmature==nil then
a._afjionArmature=a:_addArmature("fubenjian",a.Panel_fight)
end
elseif a._mapType==ChickenCityMapAccount.MAP_TYPE_2 then
if a._afjionArmature==nil then
a._afjionArmature=a:_addArmature("fubenjian",a.Panel_fight)
end
else
a._afjionArmature=a:_removeArmature(a._afjionArmature)
end
else
a._afjionArmature=a:_removeArmature(a._afjionArmature)
end
end
function _freshMyAreaArmature(a)
local b,c=g.mainData.chickenCityData:getPlayerAreaPos()
if b==a._areaDto.areaId then
if a._armatureDown==nil then
a._armatureDown=a:_addArmature("chengchijiemianTX_wodeweizhi_down",a.Panel_down)
end
if a._armatureUp==nil then
a._armatureUp=a:_addArmature("chengchijiemianTX_wodeweizhi_up",a.Panel_up)
end
local d=g.mainData.chickenCityData:isOut()and ChickenCityMapAccount.MAP_TYPE_2 or ChickenCityMapAccount.MAP_TYPE_1
a._armatureUp:setVisible(a._mapType==d)
a._armatureDown:setVisible(a._mapType==d)
else
a._armatureDown=a:_removeArmature(a._armatureDown)
a._armatureUp=a:_removeArmature(a._armatureUp)
end
end
function _addArmature(a,b,c)
local d=CCArmature:create(b)
local e=d:getAnimation()
e:play(b,-1,-1,1)
c:addNode(d)
return d
end
function _removeArmature(a,b)
if not tolua.isnull(b)then
b:removeFromParentAndCleanup(true)
end
b=nil
return b
end
function _maskAct(a)
if not a._isAct then
a._isAct=true
local b=CCArray:create()
b:addObject(CCFadeTo:create(1.5,0.8*255))
b:addObject(CCFadeTo:create(1.5,1*255))
a.ImageMask:runAction(CCRepeatForever:create(CCSequence:create(b)))
end
end
function _addCityIconTouchEvent(a,b)
a._isSending=false
b:registerTouchEvent(function(b,c,d)
if not a._isTouchEnabled then return end
if b==1 then
a.oldp=ccp(c,d)
a.ismove=false
AudioEngine.playEffectByID(g.soundConst.SOUND_CLICK_BUILD)
a.touchSprite:setScale(0.9)
g.util:shader(a.touchSprite,1,true,true)
else
if b==2 then
if a.ismove==false then
local e=ccp(c,d)
a.ismove=a:_isMove(a.oldp,e)
end
elseif b==3 then
if a.ismove==false then
a:_openArea()
end
a.oldp=nil
a.ismove=false
else
a.oldp=nil
a.ismove=false
end
if not a.ismove then
a.touchSprite:setScale(1)
g.util:shader(a.touchSprite,0,true)
end
end
end)
end
MOVE_DIS=20
_B(_M,"_isMove",3282,"_dis",5718)
function _openArea(a)
if a._isSending==false then
a._isSending=true
a._proxy:csGetAreaData(a._areaDto,1,function(b)
a._isSending=false
if b then
local c={areaDto=a._areaDto}
g.moduleManager.open(g.panelNameConst.chickenCityAreaPanel,c)
end
end)
end
end
function setTouchSpriteEnabled(a,b)a._isTouchEnabled=b end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/chickenCity/compnent/ChickenCityAreaBgItem",function(...) module(...,_SU"BaseUI",_PS)
function dispose(a)a:removeArmatureRes()super.dispose(a)end
_B(_M,"ctor",223,"removeArmatureRes",3917)
function resetData(a,b)
a:removeArmatureRes()
local c=g.databaseManager.backgroundReader:getInfoById(b)
local d=ImageView:create()
d:setAnchorPoint(ccp(0,0))
d:loadTexture(string.format("%s%s.jpg",g.resPathConst.CopyBg,c.pic))
a:addChild(d)
a._width=d:getContentSize().width
a._height=d:getContentSize().height
a._urlMap={}
for e,f in ipairs(c.effectIds)do
local h=g.databaseManager.backgroundEffectReader:getRowById(f.id)
local i=string.format("common/%s",h.name)
a._urlMap[#a._urlMap+1]=i
g.assetManager:loadRes(i)
local j=CCArmature:create(h.name)
j:setPosition(ccp(f.x,f.y))
local k=j:getAnimation()
k:play(h.name,-1,-1,1)
a:addNode(j)
end
end
_B(_M,"getWidth",76,"getHeight",52,"createInstance",239) end)
_R("game/modules/chickenCity/compnent/ChickenCityAreaLittleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
_B(_M,"ctor",2391)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_page_cell")
a:addChild(a.panel)
a.Label_page=a.panel:getUIByName("Label_page")
a.Button_page=a.panel:getUIByName("Button_page")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
end
function setData(a,b,c)
super.setData(a,b)
a._data=b
a._index=c
a.Label_page:setText(lang("translate_2295")..a._index)
end
function setSelected(a)
super.setSelected(a)
a._proxy:changePage(a._index)
a.Button_page:setBright(false)
a.Button_page:setTouchEnabled(false)
end
function cancelSelected(a)
super.cancelSelected(a)
a.Button_page:setBright(true)
a.Button_page:setTouchEnabled(true)
end
function _creatEventTb(a)
local b={}
b.Button_page=function()a:cellSelectedBySelf()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_page=2
return b
end end)
_R("game/modules/chickenCity/compnent/ChickenCityBuffCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_arm_cell")
a:addChild(a.panel)
a.Image_arm=a.panel:getUIByName("Image_arm")
end
function setData(a,b,c)
super.setData(a,b)
a._data=b
a._index=c
local d={g.priceTypeConst.ITEM,a._data.record.id,0}
local e=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_2,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if e then
a.Image_arm:addChild(e)
end
end end)
_R("game/modules/chickenCity/compnent/ChickenCityHeroItem",function(...) module(...,_SU"BaseUI",_PS)
LihuiSprite=_RU"lihui.LihuiSprite"
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
_B(_M,"createInstance",199,"dispose",1667,"ctor",2391)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_people")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_fighting=a.panel:getUIByName("Label_fighting")
a.panel_hero=a.panel:getUIByName("Panel_people")
a.Image_arm=a.panel:getUIByName("Image_arm")
a.Label_number=a.panel:getUIByName("Label_number")
g.util.addLabelStroke(a.Label_fighting,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_name,ccc3(0,0,0))
end
function resetData(a,b,c)
a._heroDto=b
a._pos=c
a.Label_fighting:setText(a._heroDto.power)
a.Label_name:setText(a._heroDto.name)
if a._heroDto.isNpc then
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(1)))
else
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
end
a.Label_number:setText(string.format(lang("translate_1667"),a._heroDto.position))
a:freshBuff()
a:_showHeroView()
end
function freshBuff(a)
local b,c=g.mainData.chickenCityData:getPlayerAreaPos()
a.Image_arm:setVisible(false)
if a._heroDto:isHasBuff()and b==a._heroDto.areaId and not g.mainData.chickenCityData:isOut()then
local d=a._proxy:getAreaDtoByAreaId(b)
local e=d:getPageByPos(a._heroDto.position)
local f=d:getPageByPos(c)
if e==f then
a.Image_arm:setVisible(true)
end
end
end
function _showHeroView(a)a:_addArmature()end
function _addArmature(a)
local b=a._heroDto:getMotionId()
if a._showMontionId and a._showMontionId==b then return end
a:_removeHeroView()
a:_loadHeroRes(b)
local c={type=g.modelConst.MT_NPC,
motion_id=b,
npcData={}
}
a.armature=g.actionDisplayManager:creatActionSprite(c)
if a._heroDto.isNpc then
a.armature:setScale(1)
else
local d=g.databaseManager.chickenConfigReader:getDbByKey("scale")or 1000
a.armature:setScale(d/1000)
end
a.panel_hero:addNode(a.armature)
end
_B(_M,"_removeHeroView",5156,"_loadHeroRes",4710,"_clearHeroRes",3784)
function _openHeroinfo(a)
local b={heroDto=a._heroDto}
g.moduleManager.open(g.panelNameConst.chickenCityHeroinfoPanel,b)
end
function _creatEventTb(a)
local b={}
b.Panel_people_touch=function()a:_openHeroinfo()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Panel_people_touch=55
return b
end end)
_R("game/modules/chickenCity/compnent/ChickenCityHonourRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_reward_cell2")
a:addChild(a.panel)
a.Label_rank=a.panel:getUIByName("Label_rank")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_desc=a.panel:getUIByName("Label_des")
a.Panle_head=a.panel:getUIByName("Panel_head")
end
function setData(a,b,c)a._data=b a._index=c end end)
_R("game/modules/chickenCity/compnent/ChickenCityMap",function(...) module(...,_SU"BaseUI",_PS)
SpecialLayer=_RU"SpecialLayer"
ChickenAreaItem=_RM"chickenCity.compnent.ChickenAreaItem"
_bgLayer=nil
_areaLayer=nil
_cityLayer=nil
_areaItemMap=nil
_B(_M,"createInstance",198)
function dispose(a)a:_clearAreaItem()super.dispose(a)end
function ctor(a,b)
super.ctor(a)
a._accountDto=b
a:_initLayer()
a:_setBg()
a:_setArea()
end
function _initLayer(a)
a._bgLayer=CCLayer:create()
a._areaLayer=CCLayer:create()
a:addChild(a._bgLayer,1)
a:addChild(a._areaLayer,2)
local b=a:getTouchPriority()
a._bgLayer:setTouchPriority(b-1)
a._areaLayer:setTouchPriority(b-2)
end
function _setBg(a)
local b,c=0,0
for d,e in ipairs(a._accountDto.mapPicUrlTb)do
local f=ImageView:create()
f:setAnchorPoint(ccp(0.5,0.5))
f:loadTexture(e)
a._bgLayer:addChild(f)
f:setPositionX(b+f:getSize().width/2)
f:setPositionY(f:getSize().height/2)
b=f:getSize().width+b
c=f:getSize().height
end
a:setContentSize(CCSize(b,c))
a._width=b
a._height=c
end
function _setArea(a)
a._areaItemMap={}
for b,c in pairs(a._accountDto.areaDataMap)do
local d=ChickenAreaItem:new({areaDto=c,mapType=a._accountDto.mapType})
a._areaItemMap[b]=d
a._areaLayer:addChild(d)
d:freshStateByMapType(a._accountDto.mapType)
local e=a._areaLayer:convertToNodeSpace(ccp(c.record.city_loaction[1],c.record.city_loaction[2]))
d:setPosition(e)
d:setMaskPosition()
end
end
function changeMapType(a,b)
a._accountDto.mapType=b
for c,d in pairs(a._areaItemMap)do
d:freshStateByMapType(b)
end
end
function getMapType(a)return a._accountDto.mapType end
function _clearAreaItem(a)
local b=a._areaItemMap or{}
for c,d in pairs(b)do
d:dispose()
end
end
function setAreaItemTouchEnable(a,b)
for c,d in pairs(a._areaItemMap)do
d:setTouchSpriteEnabled(b)
end
end end)
_R("game/modules/chickenCity/compnent/ChickenCityNewsCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_news_cell")
a:addChild(a.panel)
a.Label_record=a.panel:getUIByName("Label_record")
end
function setData(a,b,c)
super.setData(a)
a._data=b
a._index=c
local d=g.databaseManager.chickenCityReader:getRowById(a._data.areaId)
local e=string.format(lang("translate_2296"),a._data.winer.name,d.name,a._data.loser.name)
a.Label_record:setText(e)
end end)
_R("game/modules/chickenCity/compnent/ChickenCityNewsItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChickenCityNewsCell=_RM"chickenCity.compnent.ChickenCityNewsCell"
_B(_M,"createInstance",199)
function dispose(a)
a:_removeNote()
a._newslistView:dispose()
super.dispose(a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CHICKENCITY_NEWS_FRESH,a)end
function _addNote(a)regNotification(g.noteConst.NOTE_CHICKENCITY_NEWS_FRESH,a._freshData,a)end
_B(_M,"ctor",1756)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_news")
a:addChild(a.panel)
a.ListView_news=a.panel:getUIByName("ListView_news")
a._newslistView=ListViewWithBaseCellAdapter:new()
a._newslistView:regUI(a.ListView_news,ChickenCityNewsCell,60,1,1,300,1)
a:_freshData()
end
function _freshData(a)
local b=g.mainData.chickenCityData:getNewsData()
a._newslistView:resetData(b)
end end)
_R("game/modules/chickenCity/compnent/ChickenCityRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_list_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_head=a.panel:getUIByName("Image_head")
a.Label_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Label_level=a.panel:getUIByName("Label_number")
a.Image_ranking=a.panel:getUIByName("Image_ranking")
a.Label_ranking=a.panel:getUIByName("Label_ranking")
a.Image_rankBg=a.panel:getUIByName("Image_lvBg")
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Image_choose=a.panel:getUIByName("Image_choose")
a.Image_choose:setVisible(false)
a.powerNum=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.powerNum)
a.headIcon=HeadIcon:new()
a.Image_head:addChild(a.headIcon)
end
function setData(a,b,c)
super.setData(a,b,c)
a._heroDto=b
a._index=c
if next(b)==nil then
a:_setVisible(false)
a.Label_name:setText(lang("ui_278"))
a:_setRank()
return
else
a:_setVisible(true)
end
local d=string.format(".s%s",a._heroDto.serverId%10000)
a.Label_name:setText(a._heroDto.name..d)
a.powerNum:setText(a._heroDto.power)
a.Label_level:setText(a._heroDto.level)
local e={}
e.utid=a._heroDto:getMainHeroId()
e.size=88
e.quality=g.databaseManager.heroReader:getRowById(e.utid).init_quality
e.fashionId=a._heroDto.dressId
a.headIcon:setData(e)
a:_setRank()
end
function _setRank(a)
a.Label_ranking:setText(a._index)
if a._index>3 then
a.Label_ranking:setVisible(true)
a.Image_rankBg:setVisible(true)
a.Image_ranking:setVisible(false)
else
a.Label_ranking:setVisible(false)
a.Image_rankBg:setVisible(false)
a.Image_ranking:setVisible(true)
a.Image_ranking:loadTexture(string.format("%spublic_icon_rank%s.png",g.resPathConst.PublicSourceIcon,a._index))
end
end
function _setVisible(a,b)
a.headIcon:setVisible(b)
a.Label_level:setVisible(b)
a.powerNum:setVisible(b)
end
function setSelected(a,b)a.Image_choose:setVisible(true)end
function cancelSelected(a)a.Image_choose:setVisible(false)end
function _creatEventTb(a)
local b={}
b.Image_bg=function()a:cellSelectedBySelf()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Image_bg=2
return b
end end)
_R("game/modules/chickenCity/compnent/ChickenCityRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChickenCityRewardIconCell=_RM"chickenCity.compnent.ChickenCityRewardIconCell"
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_reward_cell")
a:addChild(a.panel)
a.Label_rank=a.panel:getUIByName("Label_rank")
a.Listview_rewards=a.panel:getUIByName("ListView_rewards")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.Listview_rewards,ChickenCityRewardIconCell,100,0,1,100,0)
end
function setData(a,b,c)
a._data=b
a.Label_rank:setText(b.title)
Logger.showTrace("====奖励 = %s",a._data.rewards)
a._listView:resetData(a._data.rewards)
end end)
_R("game/modules/chickenCity/compnent/ChickenCityRewardIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end end)
_R("game/modules/chickenCity/compnent/ChickenCityUI",function(...) module(...,_SU"BaseUI",_PS)
ChickenCityMapAccount=_RS"chickenCity.ChickenCityMapAccount"
ChickenCityNewsItem=_RM"chickenCity.compnent.ChickenCityNewsItem"
ChickenCityProxy=_RM"chickenCity.ChickenCityProxy"
chickenCityConst=_RC"ChickenCityConst"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
if a._trrigeTimer then
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
end
if a._newsItem then
a._newsItem:dispose()
end
super.dispose(a)
end
function _addNote(a)
g.mainData.chickenCityData:bindSetter("_isOut",a._freshBtnOut,a)
g.mainData.chickenCityData:bindSetter("_challengeNum",a._freshDataView,a)
end
function _removeNote(a)
g.mainData.chickenCityData:unbindSetter("_isOut",a)
g.mainData.chickenCityData:unbindSetter("_challengeNum",a)
end
function ctor(a,b)
super.ctor(a)
a._proxy=ChickenCityProxy:ins()
a._parent=b
a:_initLyout()
a:_initUI()
a:_addNote()
end
function _initLyout(a)
a.panel=g.baseJsonUI:new("UI_chicken_city_map")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_refreshTime=a.panel:getUIByName("Label_refreshTime")
a.Button_loser=a.panel:getUIByName("Button_loser")
a.Button_taotai=a.panel:getUIByName("Button_taotai")
a.Label_remain=a.panel:getUIByName("Label_remain")
a.Label_restore=a.panel:getUIByName("Label_restore")
a.Label_huifu=a.panel:getUIByName("Label_huifu")
a.Panel_news=a.panel:getUIByName("Panel_news")
a:_freshBtnOut()
end
function _initUI(a)
a:_freshDataView()
a:_addTimeTriger()
a._newsItem=ChickenCityNewsItem:new()
a.Panel_news:addChild(a._newsItem)
end
function _freshDataView(a)
local b=g.mainData.chickenCityData:getChallengeNum()
a.Label_remain:setText(b)
local c=g.mainData.chickenCityData:getRstoreLastFinishTime()-g.timeManager:getServerTime()
local d=g.databaseManager.chickenConfigReader:getDbByKey("point")
if c>0 and b<d then
a.Label_restore:setVisible(true)
a.Label_huifu:setVisible(true)
a.Label_restore:setText(g.timeUtil:getTimeStringLongTime(c,true))
else
a.Label_restore:setVisible(false)
a.Label_huifu:setVisible(false)
end
local e=g.databaseManager.chickenConfigReader:getRowById(1).refresh_cd
local f=g.mainData.chickenCityData:getLastFreshBattleTime()
local h=g.timeManager:getServerTime()
if h-f>e then
a.panel:getUIByName("Label_refresh_cd"):setVisible(false)
else
a.panel:getUIByName("Label_refresh_cd"):setVisible(true)
local i=f+e-h
a.panel:getUIByName("Label_refresh_cd"):setText(g.timeUtil:getTimeStringLongTime(i,true))
end
end
function _freshBtnOut(a)
if g.mainData.chickenCityData:isOut()then
a.Button_loser:setVisible(true)
a.Button_taotai:setVisible(false)
else
a.Button_loser:setVisible(false)
a.Button_taotai:setVisible(false)
end
end
function _addTimeTriger(a)
local b=g.mainData.chickenCityData:getFinishTime()-g.timeManager:getServerTime()
a:_setTimeDesc()
local c=function()
a:_setTimeDesc()
a:_freshDataView()
end
a._trrigeTimer=g.timerManager:addTimer(1,c,finishTime,b,nil,nil,0)
end
function _setTimeDesc(a)
local b,c=a._proxy:getTimeStateDesc()
a.panel:getUIByName("Label_refresh"):setText(b..":")
a.Label_refreshTime:setText(g.timeUtil:getTimeStringLongTime(c,true))
end
_B(_M,"_btnBackHandler",531)
function _changeMap(a,b)
if b then
a._parent:changeMapOtherType(ChickenCityMapAccount.MAP_TYPE_1)
else
a._parent:changeMapOtherType(ChickenCityMapAccount.MAP_TYPE_2)
end
a.Button_taotai:setVisible(not b)
a.Button_loser:setVisible(b)
end
function _shuoming(a)g.moduleManager.open(g.panelNameConst.introductionPanel,60)end
function _btnAddHandler(a)a._proxy:csByChallengeNum()end
function _creatEventTb(a)
local b={}
b.Button_back=function()a:_btnBackHandler()end
b.Button_zhenfa=function()g.moduleManager.open(g.panelNameConst.formationPanel)end
b.Button_shop=function()g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_SHOP,16)end
b.Button_chat=function()g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_CHAT)end
b.Button_integralReward=function()g.moduleManager.open(g.panelNameConst.chickenCityRewardPanel)end
b.Button_explain=function()a:_shuoming()end
b.Button_loser=function()a:_changeMap(false)end
b.Button_taotai=function()a:_changeMap(true)end
b.Button_add=function()a:_btnAddHandler()end
b.Button_gengxin=function()
a._proxy:csUpdaeFmt()
end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_back=4
b.Button_zhenfa=2
b.Button_shop=2
b.Button_chat=2
b.Button_integralReward=2
b.Button_explain=2
b.Button_loser=2
b.Button_taotai=2
b.Button_add=2
b.Button_gengxin=2
return b
end end)
