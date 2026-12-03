local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/campaign/CampaignCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CampaignProxy=_RM"campaign.CampaignProxy"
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
a:_nextGuide()
d=true
if a.function_node_id~=nil and not g.mainData.openSwitchData:isAlreadyOpen(a.function_node_id,true)then
return
end
g.linkTargetManager:linkById(a.function_id)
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
_B(_M,"setData",8035,"createLayer",1857,"_open",7065,"_notOpen",7010,"setIcon",5615,"setTitleIcon",3411,"dispose",4691,"regNextGuideCb",561)
function _nextGuide(a)
if a._nextGuideCb then
a._nextGuideCb()
end
end
function getGuideBtn(a)return a.Image_bg2 end end)
_R("game/modules/campaign/CampaignPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityRechargeCell=_RM"campaign.CampaignCell"
CampaignProxy=_RM"campaign.CampaignProxy"
UIEffectUtil=_RU"UIEffectUtil"
PageNavigator=_RU"PageNavigatorUI"
function ctor(a)
super.ctor(a)
a.bgw=100
a.bg_x_dis=0
a.proxy=CampaignProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)
g.stat.sendStat(g.pointConst.POINT_CAMPAIGN)
a:setBlackBg()
a:initLayout()
a:initList()
a:addNoter()
a:panelReady()
end
_B(_M,"initLayout",7467,"initList",6049,"scorllViewEvent",6767)
function addNoter(a)regNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a.resetCell,a)end
function removeNoter(a)removeNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a)end
_B(_M,"backPanel",1750,"resetCell",171,"resetData",2139)
function _startMotion(a)
a.Button_exit:setTouchEnabled(false)
a._listViewAdapter:setTouchMovedEnabled(false)
local function b()
UIEffectUtil:delayDoCallback(a,30,function()
a:regGuide()
end)
a.Button_exit:setTouchEnabled(true)
if g.guideManager:getCurStepName()~="CampaignPanel"then
a._listViewAdapter:setTouchMovedEnabled(true)
end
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
_B(_M,"popupItem2",7529,"createTabEvent",2621,"createTabSound",1938,"getName",371)
function dispose(a)
sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)
a:unregGuide()
a:removeNoter()
a.panel=nil
a._listViewAdapter:dispose()
super.dispose(a)
end
function getGuideName(a)return"CampaignPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
local c=nil
local d=nil
local e=a.proxy:getListData()
for f,h in pairs(e)do
if h.id==b.subFlag then
c=f
end
end
Logger.showInfo("cellIndex--%s,%s",c,b.subFlag)
if c>=3 then
a._listViewAdapter:jumpToIndex(c)
d=0
else
d=1
end
g.guideUIManager:lockScreen(ccp(0,0),0,0)
a._listViewAdapter:setTouchMovedEnabled(false)
g.guideUIManager:unlockScreen()
local i=a._listViewAdapter:getCellByIndex(c)
i:regNextGuideCb(function()a:nextGuide()end)
a:_guideLogic(i:getGuideBtn())
end
function _guideLogic(a,b)
local c,d=b:getPosition()
local e=b:getSize()
if a._guideDto~=1 then
e.width=411
e.height=411
end
local f=b:getParent():convertToWorldSpace(ccp(c,d+e.height/2))
f=g.util:adapterPosition(f,false)
if a._guideDto.isLock then
g.guideUIManager:lockScreen(f,e.width/2,e.height/2)
if a._guideDto.isBlackBg then
g.guideUIManager:setBlack(f,e.width/2,e.height/2)
end
end
g.guideUIManager:showGuideFrame(f,e.width/2,e.height/2)
end
function guideClear(a)a._listViewAdapter:setTouchMovedEnabled(true)a._guideDto=nil end end)
_R("game/modules/campaign/CampaignProxy",function(...) module(...,_SC"BaseProxy",_PS)
EnCampaignProxy=_RM"campaign.EnCampaignProxy"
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
a:initLimitBtnCheckFuns()
end
_B(_M,"getResidue",3412,"getRedPointTips",2990)
function initLimitBtnCheckFuns(a)
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[79]=function()
return g.mainData.userdata.fiend_close
end
a.limitBtnCheckFuns[102]=function()
return g.mainData.userdata.passcity_close
end
a.limitBtnCheckFuns[106]=function()
return g.mainData.userdata.world_team_close
end
a.limitBtnCheckFuns[125]=function()
return g.mainData.userdata.godArm_close
end
a.limitBtnCheckFuns[196]=function()
return g.mainData.userdata.classic_war_close
end
a.limitBtnCheckFuns[5]=function()
return g.SDKUtil.getAppleReviewState()
end
a.limitBtnCheckFuns[60]=function()
return g.SDKUtil.getAppleReviewState()
end
a.limitBtnCheckFuns[119]=function()
return g.SDKUtil.getAppleReviewState()
end
end
_B(_M,"isCloseByFunId",2776)
function checkAppleReview(a,b)
if g.SDKUtil.getAppleReviewState()then
local c={2,5,6,7,8,9,10,11,12,13,14,15}
for d,e in ipairs(c)do
if e==b then
return false
end
end
end
return true
end
function getListData(a)
local b=g.databaseManager.expeditionReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.expeditionReader:getInfoById(e)
if not a:isCloseByFunId(f["function_id"])and a:checkAppleReview(e)then
table.insert(c,f)
end
end
c=a:_filterData(c,1)
return c
end
_B(_M,"_filterData",6656)
function essentialData(a)
return{g.mainData.userData,g.mainData.arenaData,g.mainData.mineData,g.mainData.rebelData,
g.mainData.bossData,g.mainData.shopArenaData,g.mainData.godAnimalTowerData,
g.mainData.fiendData,g.mainData.twinsBattleData
}
end end)
_R("game/modules/campaign/EnCampaignProxy",function(...) module(...,_SC"BaseProxy",_PS)
RpNode=_RS"redPoint.RpNode"
GodArmEnterProxy=_RM"godArmEnter.GodArmEnterProxy"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.godArmEnterProxy=GodArmEnterProxy:ins()
a:creatRpNode()
a.rpNodes={}
a.rpNodes[g.menuConst.CAMPAIGN_ARENA]=a.rpNode_arena
a.rpNodes[g.menuConst.CAMPAIGN_TOWER]=a.rpNode_tower
a.rpNodes[g.menuConst.CAMPAIGN_BOSS]=a.rpNode_boss
a.rpNodes[g.menuConst.CAMPAIGN_MINE]=a.rpNode_mine
a.rpNodes[g.menuConst.CAMPAIGN_PANJUN]=a.rpNode_panjun
a.rpNodes[g.menuConst.CAMPAIGN_PASS_CITY]=a.rpNode_passCity
a.rpNodes[g.menuConst.CAMPAIGN_CROSSBATTLE]=a.rpNode_crossBattle
a.rpNodes[g.menuConst.CAMPAIGN_GODARMENTER]=a.rpNode_godArmEnter
a.rpNodes[g.menuConst.CAMPAIGN_GODANIMAL]=a.rpNode_godAnimal
a.rpNodes[g.menuConst.CAMPAIGN_BROCHURECOPY]=a.rpNode_brochureCopy
a.rpNodes[g.menuConst.CAMPAIGN_TWINSBATTLE]=a.rpNode_twinsBattle
a.rpNodes[g.menuConst.MAIN_MENU_CLASSICS_WAR]=a.rpNode_classicsWar
a.rpNodes[g.menuConst.CAMPAIGN_DEVILCOPY]=a.rpNode_devilCopy
a.rpNodes[g.menuConst.CAMPAIGN_SOARINGCOPY]=a.rpNode_soaringCopy
a.isAddNoter=false
end
_B(_M,"addNoter",3200,"_onClearState",4019)
function creatRpNode(a)
a.rpNode_root=RpNode:new()
a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)
a.rpNode_arena=RpNode:new()
a.rpNode_arena:setLeafCheckCallback(function()return a:checkArenaRedPoint()end)
a.rpNode_root:addChild(a.rpNode_arena)
a.rpNode_boss=RpNode:new()
a.rpNode_boss:setLeafCheckCallback(function()
if g.mainData.userdata.fiend_close==true then return false end
return g.mainData.bossData:checkRedPointShow()end)
a.rpNode_root:addChild(a.rpNode_boss)
a.rpNode_mine=RpNode:new()
a.rpNode_mine:setLeafCheckCallback(function()return g.mainData.mineData:getRedPoint()end)
a.rpNode_root:addChild(a.rpNode_mine)
a.rpNode_panjun=RpNode:new()
a.rpNode_panjun:setLeafCheckCallback(function()return g.mainData.rebelData:getRedPoint()end)
a.rpNode_root:addChild(a.rpNode_panjun)
a.rpNode_tower=RpNode:new()
a.rpNode_tower:setLeafCheckCallback(function()return a:checkTowerRedPoint()end)
a.rpNode_root:addChild(a.rpNode_tower)
a.rpNode_passCity=RpNode:new()
a.rpNode_passCity:setLeafCheckCallback(function()return g.mainData.passCityData:checkRedPoint()end)
a.rpNode_root:addChild(a.rpNode_passCity)
a.rpNode_crossBattle=RpNode:new()
a.rpNode_crossBattle:setLeafCheckCallback(function()return g.mainData.crossBattleData:checkRedPoint()end)
a.rpNode_root:addChild(a.rpNode_crossBattle)
a.rpNode_godArmEnter=RpNode:new()
a.rpNode_godArmEnter:setLeafCheckCallback(function()return a:checkGodArmEnterRedPoint()end)
a.rpNode_root:addChild(a.rpNode_godArmEnter)
a.rpNode_godAnimal=RpNode:new()
a.rpNode_godAnimal:setLeafCheckCallback(function()return g.mainData.godAnimalTowerData:checkRedPoint()end)
a.rpNode_root:addChild(a.rpNode_godAnimal)
a.rpNode_brochureCopy=RpNode:new()
a.rpNode_brochureCopy:setLeafCheckCallback(function()return g.mainData.brochureCopyData:getRedPoint()end)
a.rpNode_root:addChild(a.rpNode_brochureCopy)
a.rpNode_twinsBattle=RpNode:new()
a.rpNode_twinsBattle:setLeafCheckCallback(function()return g.mainData.twinsBattleData:getRedPoint()end)
a.rpNode_root:addChild(a.rpNode_twinsBattle)
a.rpNode_classicsWar=RpNode:new()
a.rpNode_classicsWar:setLeafCheckCallback(function()return a:_checkClassicWarRed()end)
a.rpNode_root:addChild(a.rpNode_classicsWar)
a.rpNode_devilCopy=RpNode:new()
a.rpNode_devilCopy:setLeafCheckCallback(function()return g.mainData.devilCopyData:getRedPoint()end)
a.rpNode_root:addChild(a.rpNode_devilCopy)
a.rpNode_soaringCopy=RpNode:new()
a.rpNode_soaringCopy:setLeafCheckCallback(function()return g.mainData.soaringCopyData:getRedPoint()end)
a.rpNode_root:addChild(a.rpNode_soaringCopy)
end
_B(_M,"_checkClassicWarRed",3997,"checkGodArmEnterRedPoint",659)
function checkArenaRedPoint(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_10)then
return false
end
return g.mainData.arenaData:getRedPoint()
end
function checkTowerRedPoint(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_14)then
return false
end
return g.mainData.dotaData:checkEliteAttackTimes()
end
_B(_M,"getState",1307,"onRpNodeRootChange",2984)
function essentialData(a)
return{g.mainData.arenaData,g.mainData.mineData,g.mainData.rebelData,g.mainData.shopWorldBossData,g.mainData.dotaData,g.mainData.fiendData,
g.mainData.shopArenaData,g.mainData.bossData,g.mainData.passCityData,g.mainData.crossBattleData,
g.mainData.godArmCopyData,g.mainData.shopGodData,g.mainData.godArmBookData,g.mainData.godAnimalTowerData
}
end end)
