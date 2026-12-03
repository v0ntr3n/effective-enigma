local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/campaign/CampaignCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CampaignProxy=_RT"campaign.CampaignProxy"
_B(_M,"ctor",3032)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_campaign_item")
a.panel:setAnchorPoint(CCPoint(.5,.5))
a.panel:setPosition(ccp(330/2,510/2))
a:addChild(a.panel)
a.Image_title=a.panel:getUIByName("Image_title")
a.panel_lock=a.panel:getUIByName("Panel_lock")
a.Label_intro=a.panel:getUIByName("Label_intro")
a.Image_bg2=a.panel:getUIByName("Image_bg2")
a.Label_level=a.panel:getUIByName("Label_level")
local b=function(b,c)
if c==TOUCH_EVENT_BEGAN then
if a.isOpen then
a.panel:setScale(1.1)
g.util:shader(a.panel,1,false,true)
if a.sprite then
g.util:shader(a.sprite.animation,1,false,true)
end
else
g.util:shader(a.panel,1)
end
else
local d=false
if c==TOUCH_EVENT_ENDED then
if a.sound_id and a.sound_id~=0 then
AudioEngine.playEffectByID(a.sound_id)
end
d=true
if a.function_node_id~=nil and not g.mainData_TM.openSwitchData:isAlreadyOpen(a.function_node_id,true)then
return
end
g.linkTargetManager_TM:linkById(a.function_id)
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d then
if a.isOpen then
a.panel:setScale(1)
g.util:shader(a.panel,0,true)
if a.sprite then
g.util:shader(a.sprite.animation,0)
end
end
end
end
end
a.panel:setTouchEnabled(true)
a.panel:addTouchEventListener(b)
g.util.addLabelStrokeHex(a.Label_level,"000000")
g.util.addLabelStrokeHex(a.Label_intro,"261717")
end
_B(_M,"initTxBtn",8203,"initRedPoint",6281)
function setRedPoint(a,b)a.icon:setVisible(b)end
_BT(_M,"setData",8035)
_B(_M,"createLayer",1857,"_open",7065,"_notOpen",7010,"setIcon",5615,"setTitleIcon",3411,"dispose",4691) end)
_R("game/game_TM/modules_TM/campaign/CampaignPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityRechargeCell=_RT"campaign.CampaignCell"
CampaignProxy=_RT"campaign.CampaignProxy"
UIEffectUtil=_RU"UIEffectUtil"
PageNavigator=_RU"PageNavigatorUI"
function ctor(a)
super.ctor(a)
a.bgw=100
a.bg_x_dis=0
a.proxy=CampaignProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData_TM.dailyCopyData:checkAllDailyCopyData(function()
end)
a:dataReady()
end)
end
function dataReady(a)
a:setBlackBg()
a:initLayout()
a:initList()
a:addNoter()
a:panelReady()
end
_B(_M,"initLayout",7467,"initList",6049,"scorllViewEvent",6767)
function addNoter(a)
regNotification(g.menuConst_TM.NOTE_CAMPAIGN_CLEAR_STATE,a.resetCell,a)
regNotification(g.noteConst_TM.DAILY_COPY_LEVEL_PANEL,a.resetCell,a)
end
function removeNoter(a)
removeNotification(g.menuConst_TM.NOTE_CAMPAIGN_CLEAR_STATE,a)
removeNotification(g.noteConst_TM.DAILY_COPY_LEVEL_PANEL,a)
end
_B(_M,"backPanel",1750,"resetCell",171,"resetData",2139)
function _startMotion(a)
a.Button_exit:setTouchEnabled(false)
a._listViewAdapter:setTouchMovedEnabled(false)
local function b()
UIEffectUtil:delayDoCallback(a,30,function()
end)
a.Button_exit:setTouchEnabled(true)
end
local c={}
local d={}
for e,f in ipairs(a._listViewAdapter:getShowAllCell())do
f.panel:setVisible(false)
c[e]=f.panel
d[e]=f.data["appear_sound_id"]
end
a:popupItem2(c,b,d)
end
_B(_M,"popupItem2",7529,"createTabEvent",2621,"createTabSound",1938)
_BT(_M,"getName",371)
function dispose(a)
a:removeNoter()
a.panel=nil
a._listViewAdapter:dispose()
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/campaign/CampaignProxy",function(...) module(...,_SC"BaseProxy",_PS)
EnCampaignProxy=_RT"campaign.EnCampaignProxy"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.enProxy=EnCampaignProxy:ins()
a.residue={}
a.residue[5]=function()return g.mainData.arenaData:getTimesLeft()end
a.residue[8]=function()return nil end
a.residue[79]=function()return nil end
a.residue[60]=function()return nil end
a.residue[80]=function()return nil end
a.redPointTips={}
a.redPointTips[5]=a.enProxy.rpNode_arena
a.redPointTips[8]=a.enProxy.rpNode_tower
a.redPointTips[79]=a.enProxy.rpNode_boss
a.redPointTips[60]=a.enProxy.rpNode_mine
a.redPointTips[80]=a.enProxy.rpNode_panjun
a.redPointTips[102]=a.enProxy.rpNode_passCity
a.redPointTips[119]=a.enProxy.rpNode_crossBattle
a.redPointTips[125]=a.enProxy.rpNode_godArmEnter
a.redPointTips[142]=a.enProxy.rpNode_godAnimal
a.redPointTips[155]=a.enProxy.rpNode_brochureCopy
a.redPointTips[177]=a.enProxy.rpNode_twinsBattle
a.redPointTips[196]=a.enProxy.rpNode_classicsWar
a.redPointTips[205]=a.enProxy.rpNode_devilCopy
a.redPointTips[220]=a.enProxy.rpNode_soaringCopy
a.redPointTips[56]=a.enProxy.rpNode_dailyCopy
a.redPointTips[1002]=a.enProxy.rpNode_tm_arena
a:initLimitBtnCheckFuns()
end
_B(_M,"getResidue",3412,"getRedPointTips",2990)
function initLimitBtnCheckFuns(a)
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[79]=function()
return true
end
a.limitBtnCheckFuns[102]=function()
return true
end
a.limitBtnCheckFuns[106]=function()
return true
end
a.limitBtnCheckFuns[125]=function()
return true
end
a.limitBtnCheckFuns[196]=function()
return true
end
a.limitBtnCheckFuns[5]=function()
return true
end
a.limitBtnCheckFuns[60]=function()
return true
end
a.limitBtnCheckFuns[119]=function()
return false
end
end
_B(_M,"isCloseByFunId",2776)
function getListData(a)
local b=g.databaseManager_TM.expeditionReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager_TM.expeditionReader:getRowById(e)
if not a:isCloseByFunId(f["function_id"])then
table.insert(c,f)
end
end
c=a:_filterData(c,3)
return c
end
_BT(_M,"_filterData",6656)
function essentialData(a)
return{
g.mainData_TM.userdata,
g.mainData.arenaData,
g.mainData.mineData,
g.mainData.rebelData,
g.mainData.bossData,
g.mainData.shopArenaData,
g.mainData.godAnimalTowerData,
g.mainData.fiendData,
g.mainData.twinsBattleData,
g.mainData_TM.tmArenaData,
}
end end)
_R("game/game_TM/modules_TM/campaign/EnCampaignProxy",function(...) module(...,_SC"BaseProxy",_PS)
RpNode=_RS"redPoint.RpNode"
TmArenaProxy=_RT"tmArena.TmArenaProxy"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a:creatRpNode()
a.rpNodes={}
a.rpNodes[g.menuConst.CAMPAIGN_TOWER]=a.rpNode_tower
a.rpNodes[g.menuConst_TM.CAMPAIGN_TM_ARENA]=a.rpNode_tm_arena
a.rpNodes[g.menuConst_TM.MAIN_MENU_TM_DAILY_COPY]=a.rpNode_dailyCopy
a.isAddNoter=false
end
_BT(_M,"addNoter",3200)
_B(_M,"_onClearState",4019)
function creatRpNode(a)
a.rpNode_root=RpNode:new()
a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)
a.rpNode_tower=RpNode:new()
a.rpNode_tower:setLeafCheckCallback(function()return a:checkTowerRedPoint()end)
a.rpNode_root:addChild(a.rpNode_tower)
a.rpNode_tm_arena=RpNode:new()
a.rpNode_tm_arena:setLeafCheckCallback(function()return a:_checkTmArenaRed()end)
a.rpNode_root:addChild(a.rpNode_tm_arena)
a.rpNode_dailyCopy=RpNode:new()
a.rpNode_dailyCopy:setLeafCheckCallback(function()return g.mainData_TM.dailyCopyData:hasDailyCopyRedPoint()end)
a.rpNode_root:addChild(a.rpNode_dailyCopy)
end
function _checkTmArenaRed(a)
if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_1002)then
return false
end
return g.mainData_TM.tmArenaData:getRedPoint()
end
_B(_M,"_checkClassicWarRed",3997,"checkGodArmEnterRedPoint",659)
function checkArenaRedPoint(a)
if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_10)then
return false
end
return g.mainData.arenaData:getRedPoint()
end
function checkTowerRedPoint(a)
if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_14)then
return false
end
return g.mainData_TM.dotaData:checkEliteAttackTimes()
end
_B(_M,"getState",1307)
function updateState(a)
if a.rpNode_root then
a.rpNode_root:updateState()
end
TmArenaProxy:ins():addStarTimer()
end
_BT(_M,"onRpNodeRootChange",2984)
function essentialData(a)
return{
g.mainData.arenaData,
g.mainData.mineData,
g.mainData.rebelData,
g.mainData.shopWorldBossData,
g.mainData_TM.dotaData,
g.mainData.fiendData,
g.mainData.shopArenaData,
g.mainData.bossData,
g.mainData.passCityData,
g.mainData.crossBattleData,
g.mainData.godArmCopyData,
g.mainData.shopGodData,
g.mainData.godArmBookData,
g.mainData.godAnimalTowerData,
g.mainData_TM.tmArenaData,
g.mainData_TM.dailyCopyData,
}
end end)
