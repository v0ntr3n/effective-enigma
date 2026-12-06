local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RT=_P.rt local _RC=_P.rc
_R("game/game_TM/modules_TM/uiModule/GainItemCell",function()return function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",5996,"setData",2669)
function initItem(a,b)local c=g.priceTypeConst.TYPE_5 if b[1]==g.priceTypeConst.ITEM and(b[2]==0 or not a.fragmentTyps[g.itemFactory_TM:getItemTypeByTid(b[2])])then if g.itemFactory_TM:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT then c=g.priceTypeConst.TYPE_8 else local d=g.priceIconFactory_TM:getPriceQualityByTypeAndID(b[1],b[2])end end a.iconItem=g.priceIconFactory_TM:createIconById(b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a.iconItem)a.iconItem:setPosition(ccp(40,0))if b[1]==g.priceTypeConst.HERO then if b.is_awake_hero then local e=g.databaseManager_TM.heroReader:getRowById(b[2])a.iconItem:setLabelName(e.awake_name)a.iconItem:setIconHeadPic(e.awake_head_pic)end end if b[1]==g.priceTypeConst.SKIN then a.iconItem:showName(true)end end
_B(_M,"showSpiritEffect",6583,"clearData",5504,"dispose",224,"showData",2261)
_patchedFastGainCellV2=true local c=initItem
function initItem(a,b)if type(b)=="table"and a.iconItem and not tolua.isnull(a.iconItem)and a._cachedType==b[1]and a._cachedId==b[2]and not b.is_awake_hero then if a.iconItem.updateNums then a.iconItem:updateNums(b[3]or 1)end a.iconItem:setVisible(true)return end if a.iconItem and not tolua.isnull(a.iconItem)then a.iconItem:removeFromParentAndCleanup(true)end a.iconItem=nil if c then c(a,b)end a._cachedType=type(b)=="table"and b[1]or nil a._cachedId=type(b)=="table"and b[2]or nil end end end,true)
_R("game/game_TM/modules_TM/uiModule/GainItemListInfoSpecialPanel",function(...) module(...,_SM"uiModule.GainItemListInfoSpecialPanel",_PS)
GainItemCell=_RT"uiModule.GainItemCell"
function close(a)
if a._closeCb then a._closeCb()end
a:removeRes()
sendNotification(g.noteConst.NOTE_CLOSE_GAIN_PANEL)
super.close(a)
end
function moveMotion(a,b)
a._listViewAdapter:setTouchMovedEnabled(false)
local c=function(b,c)a:checkSpecialItem(b,c)end
local d=function()
a._listViewAdapter:setTouchMovedEnabled(true)
g.util:performWithDelay(a,function()a:setOutSideClose(true,true)end,0.15)
end
a:showItemsByStep(b,c,d,0.15)
end end)
_R("game/game_TM/modules_TM/uiModule/GainSignalItemShowPanel",function(...) module(...,_SM"uiModule.GainSignalItemShowPanel",_PS)
_supportsTopAnimal=false end)
_R("game/game_TM/modules_TM/uiModule/IntroductionPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",4024)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_current_introduction")
a:addWidget(a.panel)
a.title=a.panel:getUIByName("Label_title")
a.contentLV=a.panel:getUIByName("ListView_content")
a.contentLV:setDirection(SCROLLVIEW_DIR_VERTICAL)
g.util.addLabelStrokeHex(a.title,"2d1a08",1)
local b=g.databaseManager.introductionReader:getRowById(a.initData)
for c=1,b.total_num do
local d=Label:create()
d:setText(b[string.format("introduction_%d",c)])
d:setColor(ccc3(0xce,0xba,0xad))
d:setFontSize(22)
d:setFontName("FZDHTJW--GB1-0")
local e=d:getSize()
local f=math.ceil(e.width/660)
local h=f*22+16
d:setSize(CCSize(660,h))
d:ignoreContentAdaptWithSize(false)
a.contentLV:pushBackCustomItem(d)
end
a:setOutSideClose(true)
end
_BT(_M,"getName",435) end)
_R("game/game_TM/modules_TM/uiModule/ResourcesFreeCombineUI",function(...) module(...,_SU"BaseUI",_PS)
ResourcesCell=_RT"uiModule.resourcesUI.ResourcesCell"
_B(_M,"createInstance",239,"ctor",2802)
function regInfo(a,b,c,d)
a._gap=c or 24
a._data=b or{g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER}
a:_recycleCells()
a._cellArr={}
local e=0
a._width=0
a._height=0
for f,h in ipairs(a._data)do
local i=a:_createCell()
i:resetData(h,(type(d)=="table"and{d[f]}or{d})[1])
i:setPositionX(e)
i:setPositionY(0)
a._height=i:getSize().height
a._width=e+i:getSize().width
e=e+i:getSize().width+a._gap
a._cellArr[f]=i
end
a:setPosition(ccp((g.config.fixSize.width-a._width-11),595))
end
_B(_M,"_createCell",5926,"_recycleCells",5733,"setPosition",3612,"setPositionY",3388)
function setPositionX(a,b)a._container:setPositionX(b)end
function getOriginalY(a)return a._oriY end
function getPositionY(a)return a._container:getPositionY()end
function getPositionX(a)return a._container:getPositionX()end
function getPosition(a)return a._container:getPosition()end
function getSize(a)return CCSize(a._width,a._height)end
_B(_M,"_clearAllCells",4860,"backShow",2107)
function dispose(a)a:_clearAllCells()super.dispose(a)end end)
_R("game/game_TM/modules_TM/uiModule/resourcesUI/ResourcesCell",function(...) module(...,_SU"BaseUI",_PS)
LinkTargetTypeConst=_RC"LinkTargetTypeConst"
_B(_M,"createInstance",239,"ctor",129)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_current_source")
a:addChild(a._layout)
a._iconContainer=a._layout:getUIByName("Panel_icon")
a._numLbl=a._layout:getUIByName("Label_source")
a._imgPuls=a._layout:getUIByName("Image_plus")
a._bgImg=a._layout:getUIByName("Image_bg")
g.util.addLabelStroke(a._numLbl,ccc3(0x26,0x17,0x17),1)
a._layout:addEvent(a:createTabEvent())
a._layout:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Image_bg"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function createTabEvent(a)
local b={}
b["Image_bg"]=function(...)a:_link()end
return b
end
function _link(a)
if not a._onLink then return end
if a._type==g.priceTypeConst.COPPER then
g.moduleManager.open(g.panelNameConst_TM.buyCoinPanel)
elseif a._type==g.priceTypeConst.GOLD then
g.moduleManager.open(g.panelNameConst_TM.vipPanel)
elseif a._type==g.priceTypeConst.EXECUTION then
g.moduleManager.open(g.panelNameConst_TM.buyItemPopupPanel,{id=22102})
elseif a._type==g.priceTypeConst.LUCKY_EGG_TICKET then
local b=require("game.modules.activity.actEightYears.ActEightYearsProxy"):new()
b:buyTicket()
else
local c,d=g.databaseManager_TM.currentConfigReader:getBuyTokenCost()
local e=g.databaseManager.actWheelRankConfigReader:getCostByTimes(g.activityConst.ACT_WHEEL_RANK_TYPE_1,1)
if a._type==g.priceTypeConst.ITEM then
if a._data[2]==15008 then
g.moduleManager.open(g.panelNameConst_TM.buyItemPopupPanel,{id=a._data[2]})
elseif a._data[2]==19901 then
g.moduleManager.open(g.panelNameConst_TM.actDailyFundDrawBatchBuyPanel,{id=a._data[2]})
elseif a._data[2]==d then
local f=require("game.modules.raffle.RaffleProxy"):new()
f:openBuyTokenPanel(d)
elseif a._data[2]==e[2]then
local h=require("game.modules.actPowerWheel.ActPowerWheelProxy"):new()
h:openBuyItemPanel(e[2])
else
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=a._data[2]})
end
else
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="res",data=a._type})
end
end
end
_B(_M,"getSize",656,"clearData",2233)
function resetData(a,b,c)
a._imgPuls:setVisible(false)
a._data=b
if type(a._data)=="table"then
a._onLink=a._data[3]or c
else
a._onLink=c
end
if a._onLink then
a._bgImg:setTouchEnabled(true)
else
a._bgImg:setTouchEnabled(false)
end
local d=nil
if type(a._data)~="table"then
d=g.priceIconFactory_TM:createIconById(a._data,0,0,g.priceTypeConst.TYPE_6)
a:_initBind(a._data)
else
d=g.priceIconFactory_TM:createIconById(a._data[1],a._data[2],0,g.priceTypeConst.TYPE_6)
a:_initBind(a._data[1])
end
d:setBgVisible(false)
a._iconContainer:addChild(d)
if a._onLink then
a._imgPuls:setVisible(true)
end
end
function _initBind(a,b,c)
local d={}
d[g.priceTypeConst.COPPER]={
changeHandler=a._copperChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("copper",a._copperChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("copper",a)end,
}
d[g.priceTypeConst.GOLD]={
changeHandler=a._goldChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("gold",a._goldChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("gold",a)end,
}
d[g.priceTypeConst.EXECUTION]={
changeHandler=a._executionChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("execution",a._executionChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("execution",a)end,
}
d[g.priceTypeConst.ENERGY]={
changeHandler=a._energyChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("energy",a._energyChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("energy",a)end,
}
d[g.priceTypeConst.WORLDBOSS]={
changeHandler=a._bossCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("boss_coin",a._bossCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("boss_coin",a)end,
}
d[g.priceTypeConst.ARENA_COIN]={
changeHandler=a._arenaCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("arena_coin",a._arenaCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("arena_coin",a)end,
}
d[g.priceTypeConst.FAME]={
changeHandler=a._fameChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("fame",a._fameChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("fame",a)end,
}
d[g.priceTypeConst.PET_COIN]={
changeHandler=a._petCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("pet_coin",a._petCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("pet_coin",a)end,
}
d[g.priceTypeConst.TEAM_COIN]={
changeHandler=a._worldTeamCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("world_team_coin",a._worldTeamCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("world_team_coin",a)end,
}
d[g.priceTypeConst.AWAKEARM_COIN]={
changeHandler=a._awakeArmCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("awakeArm_coin",a._awakeArmCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("awakeArm_coin",a)end,
}
d[g.priceTypeConst.CROSS_COIN]={
changeHandler=a._crossBattleCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("world_person_score",a._crossBattleCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("world_person_score",a)end,
}
d[g.priceTypeConst.LORDWAR_COIN]={
changeHandler=a._lordwarCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("lordwar_coin",a._lordwarCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("lordwar_coin",a)end,
}
d[g.priceTypeConst.GODARM_COIN]={
changeHandler=a._godarmCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("godarm_coin",a._godarmCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("godarm_coin",a)end,
}
d[g.priceTypeConst.GODANIMAL_COIN]={
changeHandler=a._godAnimalCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("godanimal_coin",a._godAnimalCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("godanimal_coin",a)end,
}
d[g.priceTypeConst.HERO_SOUL]={
changeHandler=a._heroSoulChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("hero_soul",a._heroSoulChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("hero_soul",a)end,
}
d[g.priceTypeConst.TOWER_COIN]={
changeHandler=a._towerCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("tower_coin",a._towerCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("tower_coin",a)end,
}
d[g.priceTypeConst.BINGFU_COIN]={
changeHandler=a._bingfuCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("bingfu_coin",a._bingfuCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("bingfu_coin",a)end,
}
d[g.priceTypeConst.GUILD_CONTRIBUTION]={
changeHandler=a._guildContributionChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("guild_point",a._guildContributionChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("guild_point",a)end,
}
d[g.priceTypeConst.ITEM]={
changeHandler=a._bagChange,
addBindable=function()regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a._bagChange,a)end,
removeBindable=function()removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)end,
}
d[g.priceTypeConst.LUCKY_COIN]={
changeHandler=a._luckyCoinChange,
addBindable=function()g.mainData_TM.actHappyLotteryData:bindSetter("lucky_coin",a._luckyCoinChange,a)end,
removeBindable=function()g.mainData_TM.actHappyLotteryData:unbindSetter("lucky_coin",a)end,
}
d[g.priceTypeConst.HAPPY_LOTTERY_COIN]={
changeHandler=a._happyLotteryCoinChange,
addBindable=function()g.mainData_TM.actHappyLotteryData:bindSetter("happy_lottery_coin",a._happyLotteryCoinChange,a)end,
removeBindable=function()g.mainData_TM.actHappyLotteryData:unbindSetter("happy_lottery_coin",a)end,
}
d[g.priceTypeConst.GOLDEN_CUP]={
changeHandler=a._goldenCupChange,
addBindable=function()g.mainData_TM.actHappyLotteryData:bindSetter("golden_cup",a._goldenCupChange,a)end,
removeBindable=function()g.mainData_TM.actHappyLotteryData:unbindSetter("golden_cup",a)end,
}
d[g.priceTypeConst.COPPER_COIN]={
changeHandler=a._copperCupChange,
addBindable=function()g.mainData_TM.actHappyLotteryData:bindSetter("copper_cup",a._copperCupChange,a)end,
removeBindable=function()g.mainData_TM.actHappyLotteryData:unbindSetter("copper_cup",a)end,
}
d[g.priceTypeConst.POTTERY_COIN]={
changeHandler=a._potteryCupChange,
addBindable=function()g.mainData_TM.actHappyLotteryData:bindSetter("pottery_cup",a._potteryCupChange,a)end,
removeBindable=function()g.mainData_TM.actHappyLotteryData:unbindSetter("pottery_cup",a)end,
}
d[g.priceTypeConst.BROCHURE_COIN]={
changeHandler=a._brochureChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("brochure_coin",a._brochureChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("brochure_coin",a)end,
}
d[g.priceTypeConst.BROCHURE_POINT]={
changeHandler=a._brochurePointChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("strategy",a._brochurePointChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("strategy",a)end,
}
d[g.priceTypeConst.FC]={
changeHandler=a._fcChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("fc",a._fcChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("fc",a)end,
}
d[g.priceTypeConst.REBEL_COIN]={
changeHandler=a._rebelCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("rebel_coin",a._rebelCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("rebel_coin",a)end,
}
d[g.priceTypeConst.STAR_SOUL_COIN]={
changeHandler=a._starSoulChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("star_soul",a._starSoulChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("star_soul",a)end,
}
d[g.priceTypeConst.GRAIN]={
changeHandler=a._grainChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("grain",a._grainChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("grain",a)end,
}
d[g.priceTypeConst.HERO_LEGEND_COIN]={
changeHandler=a._heroLegendCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("hero_legend_coin",a._heroLegendCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("hero_legend_coin",a)end,
}
d[g.priceTypeConst.LEGEND_BOOK_COIN]={
changeHandler=a._legendBookCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("legend_book_coin",a._legendBookCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("legend_book_coin",a)end,
}
d[g.priceTypeConst.HUNT_DEER_COIN]={
changeHandler=a._huntDeerCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("huntdeer_coin",a._huntDeerCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("huntdeer_coin",a)end,
}
d[g.priceTypeConst.SUPER_CHECK_IN_SCORE]={
changeHandler=a._superCheckInScoreChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("superCheckInScore",a._superCheckInScoreChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("superCheckInScore",a)end,
}
d[g.priceTypeConst.SPIRIT_COIN]={
changeHandler=a._spiritExpChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("spirit_coin",a._spiritExpChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("spirit_coin",a)end,
}
d[g.priceTypeConst.DARK_GOLD_COIN]={
changeHandler=a._darkGoldCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("darkgold_coin",a._darkGoldCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("darkgold_coin",a)end,
}
d[g.priceTypeConst.SAVE_GOLD_COIN]={
changeHandler=a._saveGoldCoinChange,
addBindable=function()g.mainData_TM.activitySaveGoldData:bindSetter("_score",a._saveGoldCoinChange,a)end,
removeBindable=function()g.mainData_TM.activitySaveGoldData:unbindSetter("_score",a)end,
}
d[g.priceTypeConst.SAVE_GOLD_TICKET]={
changeHandler=a._saveGoldTicketChange,
addBindable=function()g.mainData_TM.activitySaveGoldData:bindSetter("_ticket",a._saveGoldTicketChange,a)end,
removeBindable=function()g.mainData_TM.activitySaveGoldData:unbindSetter("_ticket",a)end,
}
d[g.priceTypeConst.CLASSICWAR_COIN]={
changeHandler=a._classicWarCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("classic_war_coin",a._classicWarCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("classic_war_coin",a)end,
}
d[g.priceTypeConst.BINGSHU_YANBINGYU]={
changeHandler=a._classicWarYanbingyuChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("bingshu_coin",a._classicWarYanbingyuChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("bingshu_coin",a)end,
}
d[g.priceTypeConst.DEVIL_COIN]={
changeHandler=a._devilCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("devil_coin",a._devilCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("devil_coin",a)end,
}
d[g.priceTypeConst.SOARING_COIN]={
changeHandler=a._soaringCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("soaring_coin",a._soaringCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("soaring_coin",a)end,
}
d[g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN]={
changeHandler=a._godAnimalExploreCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("god_animal_explore_coin",a._godAnimalExploreCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("god_animal_explore_coin",a)end,
}
d[g.priceTypeConst.NATIONALWAR_COIN]={
changeHandler=a._nationalWarCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("country_war_coin",a._nationalWarCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("country_war_coin",a)end,
}
d[g.priceTypeConst.SKINCOIN_PURPLE]={
changeHandler=a._skincoin_purplenChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("skincoin_purple",a._skincoin_purplenChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("skincoin_purple",a)end,
}
d[g.priceTypeConst.SKINCOIN_ORANGE]={
changeHandler=a._skincoin_orangeChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("skincoin_orange",a._skincoin_orangeChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("skincoin_orange",a)end,
}
d[g.priceTypeConst.SKINCOIN_RED]={
changeHandler=a._skincoin_redChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("skincoin_red",a._skincoin_redChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("skincoin_red",a)end,
}
d[g.priceTypeConst.SKINCOIN_GOLD]={
changeHandler=a._skincoin_goldChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("skincoin_gold",a._skincoin_goldChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("skincoin_gold",a)end,
}
d[g.priceTypeConst.SKINCOIN_DARKGOLD]={
changeHandler=a._skincoin_darkgoldChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("skincoin_darkgold",a._skincoin_darkgoldChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("skincoin_darkgold",a)end,
}
d[g.priceTypeConst.BINGO_STAR]={
changeHandler=a._skincoin_bingoStarChange,
addBindable=function()g.mainData_TM.actBingoData:bindSetter("star1_num",a._skincoin_bingoStarChange,a)end,
removeBindable=function()g.mainData_TM.actBingoData:unbindSetter("star1_num",a)end,
}
d[g.priceTypeConst.BINGO_DOUBLESTAR]={
changeHandler=a._skincoin_bingoDoubleStarChange,
addBindable=function()g.mainData_TM.actBingoData:bindSetter("star2_num",a._skincoin_bingoDoubleStarChange,a)end,
removeBindable=function()g.mainData_TM.actBingoData:unbindSetter("star2_num",a)end,
}
d[g.priceTypeConst.UNIFY_WORLD_COIN]={
changeHandler=a._skincoin_unifyorldCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("unify_coin",a._skincoin_unifyorldCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("unify_coin",a)end,
}
d[g.priceTypeConst.FIRST_RIDE_COIN]={
changeHandler=a._skincoin_firstRideCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("first_ride_coin",a._skincoin_firstRideCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("first_ride_coin",a)end,
}
d[g.priceTypeConst.CROSS_GUILD_COIN]={
changeHandler=a._crossGuildCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("cross_guild_coin",a._crossGuildCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("cross_guild_coin",a)end,
}
d[g.priceTypeConst.VOUCHER_COIN]={
changeHandler=a._voucherCoinChange,
addBindable=function()g.mainData.userdata:bindSetter("voucher_coin",a._voucherCoinChange,a)end,
removeBindable=function()g.mainData.userdata:unbindSetter("voucher_coin",a)end,
}
d[g.priceTypeConst.QUSHUIYAN_SCORE]={
changeHandler=a._qushuiyanCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("qushuiyan_coin",a._qushuiyanCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("qushuiyan_coin",a)end,
}
d[g.priceTypeConst.HUNSHIXILIAN_COIN]={
changeHandler=a._hunshixilianCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("hunshixilian_coin",a._hunshixilianCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("hunshixilian_coin",a)end,
}
d[g.priceTypeConst.CROSSTECH_COIN]={
changeHandler=a._hunshiTechChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("cross_guild_tech_coin",a._hunshiTechChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("cross_guild_tech_coin",a)end,
}
d[g.priceTypeConst.SECRETPASS_SCORE]={
changeHandler=a._secretPassScoreCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("secret_pass_score",a._secretPassScoreCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("secret_pass_score",a)end,
}
d[g.priceTypeConst.EIGHT_YEARS_SCORE]={
changeHandler=a._activity8YearsScoreChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("activity_8years_score",a._activity8YearsScoreChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("activity_8years_score",a)end,
}
d[g.priceTypeConst.EIGHT_YEARS_EXCHANGE]={
changeHandler=a._activity8YearsExchangeChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("activity_8years_exchange",a._activity8YearsExchangeChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("activity_8years_exchange",a)end,
}
d[g.priceTypeConst.LUCKY_EGG_TICKET]={
changeHandler=a._activity8YearsLuckTicketChange,
addBindable=function()g.mainData_TM.actEightYearsData.luckEggData:bindSetter("lucky_ticket",a._activity8YearsLuckTicketChange,a)end,
removeBindable=function()g.mainData_TM.actEightYearsData.luckEggData:unbindSetter("lucky_ticket",a)end,
}
d[g.priceTypeConst.EIGHT_YEARS_TICKET]={
changeHandler=a._activity8YearsTurnTicketChange,
addBindable=function()g.mainData_TM.actEightYearsData.turnTableData:bindSetter("wheel_ticket",a._activity8YearsTurnTicketChange,a)end,
removeBindable=function()g.mainData_TM.actEightYearsData.turnTableData:unbindSetter("wheel_ticket",a)end,
}
d[g.priceTypeConst.TIME_MACHINE_TREASURE_COIN]={
changeHandler=a._timeMachineTreasureCoinChange,
addBindable=function()g.mainData_TM.userdata:bindSetter("tm_treasure_shop_coin",a._timeMachineTreasureCoinChange,a)end,
removeBindable=function()g.mainData_TM.userdata:unbindSetter("tm_treasure_shop_coin",a)end,
}
local e=d[b]
if not e then
Logger.showFatal("没有实现的Resources type，"..b)
return
end
a._removeBindable=e.removeBindable
e.addBindable()
e.changeHandler(a,nil,true)
a._changeHandler=e.changeHandler
a._type=b
end
function _timeMachineTreasureCoinChange(a)
if not a._numLbl then return end
local b=g.mainData_TM.userdata.tm_treasure_shop_coin
b=g.util.dealNumToWanStr(b)
a._numLbl:setText(b)
end
_BT(_M,"_activity8YearsTurnTicketChange",4626,"_activity8YearsLuckTicketChange",4625,"_hunshixilianCoinChange",4471,"_hunshiTechChange",4466,"_qushuiyanCoinChange",4474,"_secretPassScoreCoinChange",4476,"_activity8YearsScoreChange",4458,"_activity8YearsExchangeChange",4457)
_B(_M,"backShow",1770)
function _voucherCoinChange(a)
if not a._numLbl then return end
local b=g.mainData.userdata:getVoucherCoin()
b=g.util.dealNumToWanStr(b)
a._numLbl:setText(b)
end
_BT(_M,"_skincoin_unifyorldCoinChange",4484,"_skincoin_firstRideCoinChange",4469,"_skincoin_bingoStarChange",4452,"_skincoin_bingoDoubleStarChange",4451,"_skincoin_purplenChange",4480,"_skincoin_orangeChange",4479,"_skincoin_redChange",4481,"_skincoin_goldChange",4478,"_skincoin_darkgoldChange",4477,"_nationalWarCoinChange",4472,"_spiritExpChange",4482,"_devilCoinChange",4648,"_soaringCoinChange",4649,"_crossGuildCoinChange",4647,"_luckyCoinChange",4276,"_happyLotteryCoinChange",4275,"_goldenCupChange",4274,"_copperCupChange",4273,"_potteryCupChange",4277,"_brochureChange",4463,"_brochurePointChange",4464,"_fcChange",4278,"_grainChange",4279,"_heroLegendCoinChange",4280,"_legendBookCoinChange",4282,"_huntDeerCoinChange",4281,"_superCheckInScoreChange",4455,"_rebelCoinChange",4475,"_darkGoldCoinChange",4467,"_saveGoldCoinChange",4453,"_saveGoldTicketChange",4454,"_classicWarCoinChange",4465,"_classicWarYanbingyuChange",4461,"_bagChange",4076,"_guildContributionChange",4456,"_towerCoinChange",4483,"_bingfuCoinChange",4460,"_heroSoulChange",4470,"_arenaCoinChange",4459,"_fameChange",4468,"_petCoinChange",4473,"_worldTeamCoinChange",4485,"_awakeArmCoinChange",4668,"_crossBattleCoinChange",4670,"_lordwarCoinChange",4674,"_godarmCoinChange",4673,"_godAnimalCoinChange",4671,"_godAnimalExploreCoinChange",4672,"_bossCoinChange",4462,"_copperChange",4669,"_goldChange",4524,"_executionChange",5407,"_energyChange",5406,"_starSoulChange",4525)
function _showNumberAction(a,b,c,d,e,f)
d=d or""
a.srcNum=a.srcNum or c
if(e)then
a.srcNum=c
if(f)then
c=g.util.dealNumToWanStr(c)
end
b:setText(c..d)
return
end
if(c-a.srcNum==0)then
return
end
local h="%d"..d
local i=a.srcNum
local j=c-a.srcNum
a.srcNum=c
if(f)then
if(c>=100000 and i>=100000 and math.abs(c-i)>10000)or(c<100000 and i<100000)then
if(c>=100000)then
i=math.modf(i/10000)
c=math.modf(c/10000)
h=lang("arenaCs_4")..d
end
else
a:_showNumberAction2(b,j)
b:setText(g.util.dealNumToWanStr(c)..d)
return
end
end
local k={
label=b,
startNumber=i,
endNumber=c,
motionTime=0.5,
maxScale=(c-i>0 and 1.5 or 1),
motionSection=math.abs(c-i)>5 and 5 or math.abs(c-i),
strfmt=h,
callback=function()
if(tolua.isnull(a))then
return
end
a:_showNumberAction2(b,j)
local c=a.srcNum
if(f)then
c=g.util.dealNumToWanStr(a.srcNum)
end
b:setText(c..d)
end
}
g.numberUtil:numberMotion(k)
end
function _showNumberAction2(a,b,c)
local d=ui
d=Label:create()
b:addChild(d)
local e=b:getSize()
d:setFontSize(20)
d:setText((c<0 and c or"+"..c))
d:setPosition(ccp(0,0))
d:setAnchorPoint(ccp(0.5,0.5))
g.util.addLabelStroke(d,ccc3(50,50,50),1)
d:setScale(0.25)
if(c>0)then
d:setColor(ccc3(0x2f,0xf1,0x35))
else
d:setColor(ccc3(0xdc,0x37,0x37))
end
local f=CCArray:create()
f:addObject(CCScaleTo:create(0.2,1))
f:addObject(CCMoveBy:create(0.4,ccp(0,e.height*0.5)))
f:addObject(CCFadeOut:create(0.2))
f:addObject(CCCallFuncN:create(function()
d:removeFromParentAndCleanup(true)
end))
d:runAction(CCSequence:create(f))
end
function dispose(a)
if a._removeBindable then
g.numberUtil:killAllMotions()
a._removeBindable()
end
end end)
_R("game/game_TM/modules_TM/uiModule/spendGold/SpendGoldPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a:_initLayout()
if not c then
a._tips1:setText(lang("translate_607"))
a._tips2:setText(lang("translate_607"))
else
a._cancleCb=c.cancelCb
a._sureCb=c.sureCb
a._selectCb=c.selecteCb
a._spendNum=c.spendNum or 0
a.alertType=c.alertType
a._tips1:setText(c.tip1 or"")
a._tips2:setText(c.tip2 or"")
if c.cancelBtnText then
a._cancelBtn:setTitleText(c.cancelBtnText)
end
if c.sureBtnText then
a._sureBtn:setTitleText(c.sureBtnText)
end
if c.isBlackBg==true then
a:setBlackBg(not c.isBlackBg)
end
if(c["richText"])then
a:addRichText(c["richText"])
end
if a.alertType==1 then
a.pl_box:setVisible(true)
a.ck_box:setSelectedState(false)
if c.checkTips then
a._boxTips:setText(c.checkTips)
end
end
end
a:setOutSideClose(true)
end
_B(_M,"addRichText",6221,"_initLayout",8006,"_createEvents",4187,"createTabSound",4373,"_cancelHandler",1769,"clear",2) _BT(_M,"_sureBtnHandler",6012)
function dispose(a)
if a.alertType==1 and a.ck_box:getSelectedState()==true then
if a._selectCb then
a._selectCb(true)
end
end
end
_BT(_M,"getName",473) end)
