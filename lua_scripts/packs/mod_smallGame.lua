local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru _R("game/modules/smallGame/behaviorTree/BTConst",function(...)module(...,
_PS)BT_RUNING_NONE=-1 BT_RUNING_EXECUTING=0 BT_RUNING_FINISHED=1 end)_R("game/modules/smallGame/behaviorTree/BTNode",function
(...)module(...,seeall("lib.Class"),_PS)BTConst=_RM"smallGame.behaviorTree.BTConst"function ctor(a,b)a._nodeName=b a.
_childNodes={}a._runingStatus=BTConst.BT_RUNING_NONE a._precondition=nil end _B(_M,"_doEvaluate",36,"_doTransition",36)
function _doTick(a,b)return BTConst.BT_RUNING_FINISHED end function setPrecondition(a,b)a._precondition=b end function
evaluate(a,b)local c=true if a._precondition then c=a._precondition:evaluate(b)end c=c and a:_doEvaluate(b)return c end
function transition(a)a._runingStatus=BTConst.BT_RUNING_NONE a:_doTransition(paramData)end function tick(a,b)a._runingStatus=
a:_doTick(b)return a._runingStatus end function reset(a,b)a:transition(b)for c,d in ipairs(a._childNodes)do d:transition(b)
end end function addTo(a,b)b:addChildNode(a)return a end function addChildNode(a,b)table.insert(a._childNodes,b)end end)_R(
"game/modules/smallGame/behaviorTree/BTParamData",function(...)module(...,_SC"BindableData",_PS)end)_R(
"game/modules/smallGame/behaviorTree/BTTree",function(...)module(...,seeall("lib.Class"),_PS)function ctor(a,b)super.ctor(a,b
)a._root=nil a._data=nil end _B(_M,"createTree",2)function initTree(a,b)a._data=b a:createTree()end function render(a)if a.
_root:evaluate(a._data)then a._root:tick(a._data)end end function reset(a)a._root:reset(a._data)end end)_R(
"game/modules/smallGame/behaviorTree/node/BTNodePrecondition",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",
944,"_doEvaluate",101)function evaluate(a,b)return a:_doEvaluate(b)end end)_R(
"game/modules/smallGame/behaviorTree/node/composites/BTParallelNode",function(...)module(...,_SM
"smallGame.behaviorTree.BTNode",_PS)CONDITION_OR=1 CONDITION_AND=2 function ctor(a,b)super.ctor(a,b)a.finishNum=0 a.
_childrenStatus={}end function _doEvaluate(a,b)for c,d in pairs(a._childNodes)do if not d:evaluate(b)then return false end
end return true end function _doTick(a,b)if a._condition==nil then return BTConst.BT_RUNING_FINISHED end local c=0 for d,e in
ipairs(a._childNodes)do if a._childrenStatus[d]==BTConst.BT_RUNING_EXECUTING then a._childrenStatus[d]=e:tick(b)end if a.
_childrenStatus[d]==BTConst.BT_RUNING_FINISHED then c=c+1 if a._condition==CONDITION_OR then return BTConst.
BT_RUNING_FINISHED end end end if a._condition==CONDITION_AND then if a.finishNum>=#a._childNodes then return BTConst.
BT_RUNING_FINISHED end end return BTConst.BT_RUNING_EXECUTING end function _doTransition(a,b)a.finishNum=0 for c,d in ipairs(
a._childrenStatus)do a._childrenStatus[c]=BTConst.BT_RUNING_EXECUTING end for e,f in ipairs(a._childNodes)do f:transition(b)
end end function addChildNode(a,b)super.addChildNode(a,b)table.insert(a._childrenStatus,BTConst.BT_RUNING_EXECUTING)end
function setParallelCondition(a,b)a._condition=b return a end function paralCond(a,b)return a:setParallelCondition(b)end end
)_R("game/modules/smallGame/behaviorTree/node/composites/BTPrioritySelectorNode",function(...)module(...,_SM
"smallGame.behaviorTree.BTNode",_PS)function ctor(a,b)super.ctor(a,b)a._activeIndex=-1 a._lastActiveIndex=-1 end function
_checkIndex(a,b)if b<1 then return false end return true end function _doEvaluate(a,b)a._activeIndex=-1 for c,d in ipairs(a.
_childNodes)do if d:evaluate(b)then a._activeIndex=c return true end end return false end function _doTick(a,b)if a.
_activeIndex~=a._lastActiveIndex then if a:_checkIndex(a._lastActiveIndex)then a._childNodes[a._lastActiveIndex]:transition(b
)end if a:_checkIndex(a._activeIndex)then a._lastActiveIndex=a._activeIndex end end local c=a._childNodes[a._activeIndex]:
tick(b)if c==BTConst.BT_RUNING_FINISHED then a._lastActiveIndex=-1 end return c end function _doTransition(a,b)if a:
_checkIndex(a._lastActiveIndex)then a._childNodes[a._lastActiveIndex]:transition(b)end a._lastActiveIndex=-1 a._activeIndex=-
1 end end)_R("game/modules/smallGame/behaviorTree/node/composites/BTTerminalNode",function(...)module(...,_SM
"smallGame.behaviorTree.BTNode",_PS)BT_STATUS_READY=2 BT_STATUS_RUNING=3 BT_STATUS_FINISHED=4 function ctor(a,b)super.ctor(a,
b)a._status=BT_STATUS_READY end _B(_M,"_enter",36,"_exit",36)function _execute(a,b)return BTConst.BT_RUNING_EXECUTING end
function _doTick(a,b)local c=BTConst.BT_RUNING_FINISHED if a._status==BT_STATUS_READY then a:_enter(b)a._status=
BT_STATUS_RUNING end if a._status==BT_STATUS_RUNING then c=a:_execute(b)if c~=BTConst.BT_RUNING_EXECUTING then a:
_doExitReset(b)end end return c end _B(_M,"_doEvaluate",102)function _doTransition(a,b)if a._status~=BT_STATUS_READY then a:
_doExitReset(b)end end function _doExitReset(a,b)a:_exit(b)a._status=BT_STATUS_READY end end)_R(
"game/modules/smallGame/camera/BaseCameraChildLayer",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",944,
"createInstance",237,"_createLayer",237,"onCameraPosChange",103,"dispose",224)end)_R(
"game/modules/smallGame/camera/CameraLayer",function(...)module(...,_SU"BaseUI",_PS)function ctor(a,b)super.ctor(a,b)a.
options=b a:_initData()a:_initLayout()end function _initData(a)a._cameraSpeed=0 a.camera_nodes={}end _B(_M,"_initLayout",2)
function addToCamera(a,b)a:addChild(b)table.insert(a.camera_nodes,b)end function removeFromCamera(a,b)a:removeChild(b)local c
=a:getTbIndex(a.camera_nodes,b)table.remove(a.back_nodes,c)end function setCameraSpeedY(a,b)a._cameraSpeed=b end function
getCameraPosY(a)return a:getPositionY()end function updateCameraPos(a)local b=a:getPositionX()local c=a:getPositionY()-a.
_cameraSpeed a:setPosition(ccp(b,c))a:onCameraPosChange(b,c)end function onCameraPosChange(a,b,c)for d,e in ipairs(a.
camera_nodes)do if e and e.onCameraPosChange then local f,g=b,c e:onCameraPosChange(f,g)end end end function getTbIndex(a,b,c
)for d,e in ipairs(b)do if e==c then return d end end end function clearAll(a)for b,c in ipairs(a.camera_nodes)do if c then c
:dispose()c:removeFromParentAndCleanup(true)end end end function dispose(a)a:clearAll()super.dispose(a)end end)_R(
"game/modules/smallGame/enterView/EnterViewMainPanel",function(...)module(...,_SU"BasePanel",_PS)EnterViewProxy=_RM
"smallGame.enterView.EnterViewProxy"function getName(a)return g.panelNameConst.enterViewMainPanel end function addNoter(a
)regNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME,a.close,a)end function removeNoter(a)if hasNotification(g.noteConst.
ENTER_VIEW_CLOSE_SMALLGAME,a)then removeNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME,a)end end function ctor(a,b,c)
super.ctor(a)a.proxy=EnterViewProxy:ins()a.isPlayAct=a:getPlayActState()a.smallGameConfig=g.databaseManager.
smallGameConfigReader:getAllDbData()a.proxy:sendSmallGameEvent(1)g.mainData.enterViewData:resetState(
)a.proxy:checkDataAvialable(function()a:dataReady()end)end _B(_M,"dataReady",2357,"loadRes",2,"removeRes",2)function
_initLayout(a)a.panel=g.baseJsonUI:new("UI_gofood_intro")a:initWidgetVariables(a.panel)a:addWidget(a.panel)a.panel:addEvent(a
:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initPanel()end function createTabEvent(a)local b={}b[
"Button_back"]=function()a.proxy:timeScaleRefresh()a.proxy:sendSmallGameEvent(2)a:close()end b["Button_more"]=function()g.
moduleManager.open(g.panelNameConst.introductionPanel,104)end b["Button_start"]=function()g.moduleManager.open(g.
panelNameConst.enterViewChoosePanel)g.guideManager:nextStep(a._guideDto)end return b end function createTabSound(a)local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_more"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_start"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end function initPanel(a)a:initCartoonPos()end function initCartoonPos(a)local instant=g.uiEffectUtil and g.uiEffectUtil.isInstant and g.uiEffectUtil.isInstant()if a.
isPlayAct==1 or instant then for b=1,4 do local c=a.smallGameConfig[1]["manga_situation"..b][2]a["Image_comic"..b]:setPosition(ccp(c[1],
c[2]))end if a.Button_start then a.Button_start:setVisible(true)end if a.Button_more then a.Button_more:setVisible(true)end if a.Button_back then a.Button_back:setVisible(true)end if instant and a.isPlayAct~=1 then a:setPlayActState(1)end g.guideManager:register(a)else if a.Button_start then a.Button_start:setVisible(false)end if a.Button_more then a.Button_more:setVisible(false)end for d=1,4 do local e=a.smallGameConfig[1]["manga_situation"..d][1]a["Image_comic"..d
]:setPosition(ccp(e[1],e[2]))end a.Button_back:setVisible(true)a:playAction()end end function playAction(a)a:playCartoonAct1(
)end function playCartoonAct1(a)local b=a.smallGameConfig[1]["manga_situation1"][2]a.Image_comic1:stopAllActions()local c=
CCArray:create()local dt=(g.uiEffectUtil and g.uiEffectUtil.effDuration)and g.uiEffectUtil.effDuration(0.12)or 0.12 local d=CCMoveTo:create(dt,ccp(b[1],b[2]))c:addObject(d)local e=CCCallFunc:create(function()a:
playCartoonAct2()end)c:addObject(e)a.Image_comic1:runAction(CCSequence:create(c))end function playCartoonAct2(a)local b=a.
smallGameConfig[1]["manga_situation2"][2]a.Image_comic2:stopAllActions()local c=CCArray:create()local dt=(g.uiEffectUtil and g.uiEffectUtil.effDuration)and g.uiEffectUtil.effDuration(0.12)or 0.12 local d=CCMoveTo:create(dt,
ccp(b[1],b[2]))c:addObject(d)local e=CCCallFunc:create(function()a:playCartoonAct3()end)c:addObject(e)a.Image_comic2:
runAction(CCSequence:create(c))end function playCartoonAct3(a)local b=a.smallGameConfig[1]["manga_situation3"][2]a.
Image_comic3:stopAllActions()local c=CCArray:create()local dt=(g.uiEffectUtil and g.uiEffectUtil.effDuration)and g.uiEffectUtil.effDuration(0.12)or 0.12 local d=CCMoveTo:create(dt,ccp(b[1],b[2]))c:addObject(d)local e=
CCCallFunc:create(function()a:playCartoonAct4()end)c:addObject(e)a.Image_comic3:runAction(CCSequence:create(c))end function
playCartoonAct4(a)local b=a.smallGameConfig[1]["manga_situation4"][2]a.Image_comic4:stopAllActions()local c=CCArray:create()
local dt=(g.uiEffectUtil and g.uiEffectUtil.effDuration)and g.uiEffectUtil.effDuration(0.12)or 0.12 local d=CCMoveTo:create(dt,ccp(b[1],b[2]))c:addObject(d)local e=CCCallFunc:create(function()a:setPlayActState(1)if a.Button_start then a.Button_start:setVisible(true)end if a.Button_more then a.Button_more:setVisible(true)end g.
guideManager:register(a)a.Button_back:setVisible(true)end)c:addObject(e)a.Image_comic4:runAction(CCSequence:create(c))end
function getPlayActState(a)return g.localDataManager:getNumber(g.pid..g.smallGameConst.IS_PLAY_CARTOON)end function
setPlayActState(a,b)g.localDataManager:setNumber(g.pid..g.smallGameConst.IS_PLAY_CARTOON,1)end _B(_M,"dispose",2919,
"guideClear",108)function getGuideName(a)return"EnterViewMainPanel"end function guideProcess(a,b)a._guideDto=b local function
c()a:nextGuide()end if b.subFlag==1 then local d=a.Button_start a:_guideLogic(d)end end _B(_M,"_guideLogic",7722)end)_R(
"game/modules/smallGame/enterView/EnterViewProxy",function(...)module(...,_SC"BaseProxy",_PS)QuickWindow=_RM
"quicken.QuickWindow"EnterViewFinalSucFactory=_RM"smallGame.enterView.panel.finalPanel.factory.EnterViewFinalSucFactory"
EnterViewFinalFaiFactory=_RM"smallGame.enterView.panel.finalPanel.factory.EnterViewFinalFaiFactory"EnterViewFinalGuiFactory=
_RM"smallGame.enterView.panel.finalPanel.factory.EnterViewFinalGuiFactory"_B(_M,"ins",951,"ctor",223)function essentialData(a
)return{g.mainData.enterViewData}end function openFinalPanel(a,b,c,d)local e=g.mainData.enterViewData:getSmallGameType()local
f if c then f=EnterViewFinalGuiFactory:new():creatFinalPanel(e)elseif b then f=EnterViewFinalSucFactory:new():
creatFinalPanel(e)else f=EnterViewFinalFaiFactory:new():creatFinalPanel(e)end g.moduleManager.open(f,d)end function
sendFinishPass(a,b,c,d,e,f)local h=g.mainData.enterViewData:getGateDataById(c)local i=a:checkGuideGate(c)g.guideManager:
register(a)g.network:sendMsg(g.netConst.CS_SMALLGAME_FINISHPASS,function(b,c)local f=(b=="ok"and d==1)if f then
sendNotification(g.noteConst.ENTER_VIEW_FIGHT_SUCCESS)else sendNotification(g.noteConst.ENTER_VIEW_FIGHT_FAILED)end a:
openFinalPanel(f,i,e)if f or i then if not h:getIsAdopt()then h:setIsAdopt(true)sendNotification(g.noteConst.
ENTER_VIEW_GET_REWARD)g.guideManager:nextStep(a._guideDto)local j=h:getRewards()g.rewardManager:addRewardsByFixTb(j,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,j)end elseif b=="illegal"then g.alertSuspend:showAlert(lang(
"translate_3504"))end end,{h.gate_id,d})end function sendLeavePass(a,b,c,d)a:timeScaleRefresh()local e=g.mainData.
enterViewData:getGateDataById(b)g.network:sendMsg(g.netConst.CS_SMALLGAME_LEAVEPASS,function(c,e)if c=="ok"then if a:
checkGuideGate(b)then a:sendSmallGameEvent(2)end if d then d()end end end,{b,c})end function sendEnterPass(a,b,c)local d=g.
mainData.enterViewData:getGateDataById(b)g.network:sendMsg(g.netConst.CS_SMALLGAME_ENTERPASS,function(b,e)if b=="ok"or b==
true or(type(b)=="table"and(b.ret=="ok"or b.err=="ok"or next(b)==nil))then a:timeScaleClose()if c then c()end else local _msg
=(d and d.gate_normal_Db and d.gate_normal_Db.des and d.gate_normal_Db.des~="")and d.gate_normal_Db.des or lang("zyl_bag_63")
g.alertSuspend:showAlert(_msg)end end,{d.gate_id})end function sendSmallGameEvent(a,b,c)g.network:sendMsg(g.netConst.
CS_SMALLGAME_SMALLGAMEEVENT,function(a,b)if a=="ok"then if c then c()end end end,{b})end function sendCheckPass(a,b,c)local d
=g.mainData.enterViewData:getGateDataById(b)g.network:sendMsg(g.netConst.CS_SMALLGAME_ENTERPASS,function(a,b)if a=="ok"then
if c then c()end else g.alertSuspend:showAlert(d.gate_normal_Db.des)end end,{d.gate_id})end function checkGateHasOpen(a,b)
return(not b)or g.mainData.copyData:checkCopyChapterIsFinished(b)end function getGateListData(a)local b=g.mainData.
enterViewData:getGateData()return b end function checkGuideGate(a,b)local c=g.mainData.enterViewData:getGateDataById(b)local
d=c.gate_normal_Db.newplayer==1 local e=not c:getIsAdopt()local f=g.isNewPlayer return d and e and f end _B(_M,
"timeScaleClose",4234,"timeScaleRefresh",7126)function getGuideName(a)return"EnterViewProxy"end _B(_M,"guideClear",2226,
"guideProcess",556)end)_R("game/modules/smallGame/enterView/cell/EnterViewGateCell",function(...)module(...,_SU
"BaseListViewCell",_PS)EnterViewProxy=_RM"smallGame.enterView.EnterViewProxy"GateRewardCell=_RM
"smallGame.enterView.cell.GateRewardCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function ctor(a)super.
ctor(a)a.proxy=EnterViewProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_gofood_chosecell")a:
initWidgetVariables(a.panel)a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createInstance",239)function createTabEvent(a)local b={}b["Button_start"]
=function()local b=function()local b=g.mainData.enterViewData:getBranchGateDataById(a.data.gate_id)g.moduleManager.open(g.
panelNameConst.goFoodFightPanel,{gate_data=b})end a.proxy:sendEnterPass(a.data.gate_id,b)a:guideNextStep()end return b end
function createTabSound(a)local b={}b["Button_start"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function setData(a,b)a.
data=b a.isUnlock=a.proxy:checkGateHasOpen(a.data.gate_normal_Db.copyid)a.isGet=a.data:getIsAdopt()a:initCell()end function
initCell(a)a.Label_name:setText(a.data.gate_normal_Db.name)a.Label_limit:setText(a.data.gate_normal_Db.des)g.util.
addLabelStrokeHex(a.Label_chose,"9a321e")a:initDes()a:initRewardList()a:refreshRewardList()end function initDes(a)if a.
isUnlock then a.Image_lock:setVisible(false)a.Button_start:setVisible(true)else a.Image_lock:setVisible(true)a.Button_start:
setVisible(false)end end function initRewardList(a)if a.ListView_rewards and a.ListView_rewards.getSize then local _sz=a.
ListView_rewards:getSize()if _sz and _sz.width<276 then a.ListView_rewards:setSize(CCSize(276,_sz.height))end end a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_rewards,nil,86,4,1,80,0)a.
_listViewAdapter:regCellCreater(a.cellCreaterFunc,a)end function cellCreaterFunc(a)local b=GateRewardCell:new()b:setCellType(
"GateRewardCell")b:setGetSt(a.isGet)return b end function refreshRewardList(a)local b=a.data.gate_normal_Db.reward a.
_listViewAdapter:resetData(b)end _B(_M,"dispose",2941,"regGuideNextStepCb",562,"guideNextStep",2117)end)_R(
"game/modules/smallGame/enterView/cell/GateRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",1019)
function initlayout(a)a.panel=g.baseJsonUI:new("UI_gofood_itemcell")a:initWidgetVariables(a.panel)a:addChild(a.panel)a:
setSize(a.panel:getSize())end function setData(a,b)if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a.
_icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.
Panel_item:addChild(a._icon)if b.effect then local c={}c.type=g.modelConst.MT_NORMALEFFECT c.motion_id="touxiangkuang_up"c.
path="MagicEffect/"a.effectSprite=g.actionDisplayManager:getActionSprite(c)a.effectSprite:playArmature("touxiangkuang_up")a.
effectSprite:playArmatureWithIndex(0)a.effectSprite:play()a.effectSprite:setAnchorPoint(ccp(0.5,0.5))a.effectSprite:setScale(
0.8)a._icon:addNode(a.effectSprite)a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))end
end function setGetSt(a,b)a.Image_gou:setVisible(b)end _B(_M,"dispose",224)end)_R(
"game/modules/smallGame/enterView/dto/GateDto",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",950)function
initData(a,b)a.gate_id=b.gate_id a.gate_normal_Db=b.gate_normal_Db a.isAdopt=b.isAdopt end function getUnlockId(a)return a.
gate_normal_Db.copyid end function getIsAdopt(a)return a.isAdopt end function setIsAdopt(a,b)a.isAdopt=b end function
getRewards(a)return a.gate_normal_Db.reward end end)_R("game/modules/smallGame/enterView/panel/EnterViewChoosePanel",function
(...)module(...,_SU"BasePanel",_PS)EnterViewProxy=_RM"smallGame.enterView.EnterViewProxy"EnterViewGateCell=_RM
"smallGame.enterView.cell.EnterViewGateCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function getName(a)
return g.panelNameConst.enterViewChoosePanel end function addNoter(a)regNotification(g.noteConst.ENTER_VIEW_GET_REWARD,a.
refreshPanel,a)regNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME,a.close,a)end function removeNoter(a)if
hasNotification(g.noteConst.ENTER_VIEW_GET_REWARD,a)then removeNotification(g.noteConst.ENTER_VIEW_GET_REWARD,a)end if
hasNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME,a)then removeNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME,a)end
end function ctor(a,b,c)super.ctor(a,b)a.proxy=EnterViewProxy:ins()a:dataReady()end function dataReady(a)a:loadRes()a:
addNoter()a:_initLayout()a:panelReady()g.guideManager:register(a)end _B(_M,"loadRes",2,"removeRes",2)function _initLayout(a)a
.panel=g.baseJsonUI:new("UI_gofood_chose")a:initWidgetVariables(a.panel)a:addWidget(a.panel)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initPanel()a:setOutSideClose(true)end _B(_M,
"createTabEvent",533,"createTabSound",533)function initPanel(a)a:iniListView()a:refreshView()end function refreshPanel(a)a:
refreshView()end function iniListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.
ListView_item,nil,117,10,1)a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)end function cellCreaterFunc(a)local b=
EnterViewGateCell:new()b:setCellType("EnterViewGateCell")return b end function refreshView(a)local b=g.mainData.enterViewData
:getGateData()a._listViewAdapter:resetData(b)end function dispose(a)a:removeNoter()a:removeRes()if a._listViewAdapter then a.
_listViewAdapter:dispose()a._listViewAdapter=nil end g.guideManager:unregister(a)super.dispose(a)end function getGuideName(a)
return"EnterViewChoosePanel"end _B(_M,"guideClear",108)function guideProcess(a,b)a._guideDto=b local function c()a:nextGuide(
)end local d=nil if b.subFlag==1 then d=a._listViewAdapter:getCellByIndex(1)elseif b.subFlag==2 then d=a._listViewAdapter:
getCellByIndex(2)elseif b.subFlag==3 then d=a._listViewAdapter:getCellByIndex(3)end a._listViewAdapter:setTouchMovedEnabled(
false)d:regGuideNextStepCb(function()g.guideManager:nextStep(a._guideDto)a._listViewAdapter:setTouchMovedEnabled(true)end)a:
_guideLogic(d.Button_start)end _B(_M,"_guideLogic",7722)end)_R(
"game/modules/smallGame/enterView/panel/finalPanel/EnterViewBaseFinalPanel",function(...)module(...,_SU"BasePanel",_PS)
EnterViewProxy=_RM"smallGame.enterView.EnterViewProxy"function getName(a)return"EnterViewBaseFinalPanel"end _B(_M,"addNoter",
2,"removeNoter",2,"loadRes",2,"removeRes",2,"createTabEvent",533,"createTabSound",533)function ctor(a,b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
branch_data=c.branch_data a.proxy=EnterViewProxy:ins()end function dataReady(a)a:loadRes()a:addNoter()a:initLayout()a:
panelReady()end _B(_M,"initLayout",2)function initPanel(a)a.Panel_suc=a:getSucPanel()a:updatePanelPos()a:refreshScore()a:
addEnterAction()end function addEnterAction(a,b)a:playEnterAudio()a.Panel_suc:stopAllActions()a.Panel_suc:setScale(0)local c=
CCArray:create()local d=CCScaleTo:create(1,1)c:addObject(d)local e=CCCallFunc:create(function()end)c:addObject(e)a.Panel_suc:
runAction(CCSequence:create(c))end function clickOutSideHandler(a)super.clickOutSideHandler(a)a.proxy:sendLeavePass(a.
branch_data.gate_id,1)sendNotification(g.noteConst.ENTER_VIEW_CLOSE_FIGHTPANEL)g.bgMusicManager:playDefaultBgMusic()g.
bgMusicManager:playMusic(g.panelNameConst.enterViewMainPanel)a:clickCb()end _B(_M,"clickCb",2,"getSucPanel",2,
"updatePanelPos",2,"playEnterAudio",2,"refreshScore",2,"dispose",1684)end)_R(
"game/modules/smallGame/enterView/panel/finalPanel/EnterViewFailedPanel",function(...)module(...,_SM
"smallGame.enterView.panel.finalPanel.EnterViewBaseFinalPanel",_PS)function getName(a)return g.panelNameConst.
enterViewFailedPanel end _B(_M,"ctor",2322)function initLayout(a)a.panel=g.baseJsonUI:new("UI_gofood_jiesuan2")a:
initWidgetVariables(a.panel)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:initPanel()a:setOutSideClose(true)end function getSucPanel(a)return a.Panel_fail end function
updatePanelPos(a)local b=a.panel:getContentSize().width/2 local c=a.panel:getContentSize().height/2 a.Panel_fail:setPosition(
ccp(b,c))end function playEnterAudio(a)AudioEngine.stopMusic()local b=g.databaseManager.smallGameConfigReader:getAllDbData()
local c=b[1].lose_sound AudioEngine.playEffectByID(c)end function refreshScore(a)a.Label_score_2_num:setText(a.branch_data:
getScore())end function clickCb(a)super.clickCb(a)end _B(_M,"dispose",1684)end)_R(
"game/modules/smallGame/enterView/panel/finalPanel/EnterViewGuideFinalPanel",function(...)module(...,_SM
"smallGame.enterView.panel.finalPanel.EnterViewBaseFinalPanel",_PS)copyProxy=_RM"copy.CopyProxy"function getName(a)return g.
panelNameConst.enterViewGuideFinalPanel end _B(_M,"ctor",2322)function dataReady(a)super.dataReady(a)g.guideManager:register(
a)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_gofood_jiesuan3")a:initWidgetVariables(a.panel)a:addWidget(a.panel)a
.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initPanel()a:setBlackBg(false)end
function _beforeLoginBattle(a)print("fight=================")GuideConst=require("game.consts.GuideConst")local function b(b
)sendNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME)a:close()g.guideUIManager:showFirstFightUI()end local c=GuideConst.
FIRST_COPY_ID copyProxy:ins():fightById(c,b,true,true)end function createTabEvent(a)local b={}b["Button_jixu"]=function()a:
onBtnCb()end return b end function createTabSound(a)local b={}b["Button_jixu"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
function getSucPanel(a)return a.Panel_jieshu end function updatePanelPos(a)local b=a.panel:getContentSize().width/2 local c=a
.panel:getContentSize().height/2 a.Panel_jieshu:setPosition(ccp(b,c))end _B(_M,"playEnterAudio",3871,"refreshScore",2)
function onBtnCb(a)local b=function()g.bgMusicManager:playDefaultBgMusic()g.bgMusicManager:playMusic(g.panelNameConst.
enterViewMainPanel)if a.branch_data.gate_id==1 then a:_beforeLoginBattle()g.guideManager:nextStep(a._guideDto)else
sendNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME)g.guideManager:nextStep(a._guideDto)a:close()end end a:sendStat(b)end
function sendStat(a,b)a.proxy:sendLeavePass(a.branch_data.gate_id,1,b)end _B(_M,"dispose",2919)function getGuideName(a)return
"EnterViewGuideFinalPanel"end _B(_M,"guideClear",108)function guideProcess(a,b)a._guideDto=b if b.subFlag==1 then local c=a.
Button_jixu a:_guideLogic(c)end end _B(_M,"_guideLogic",7722)end)_R(
"game/modules/smallGame/enterView/panel/finalPanel/EnterViewSuccessPanel",function(...)module(...,_SM
"smallGame.enterView.panel.finalPanel.EnterViewBaseFinalPanel",_PS)function getName(a)return g.panelNameConst.
enterViewSuccessPanel end _B(_M,"ctor",2322)function initLayout(a)a.panel=g.baseJsonUI:new("UI_gofood_jiesuan")a:
initWidgetVariables(a.panel)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:initPanel()a:setOutSideClose(true)end function getSucPanel(a)return a.Panel_success end function
updatePanelPos(a)local b=a.panel:getContentSize().width/2 local c=a.panel:getContentSize().height/2 a.Panel_success:
setPosition(ccp(b,c))end _B(_M,"playEnterAudio",3871)function refreshScore(a)a.Label_score_1_num:setText(a.branch_data:
getScore())end function clickCb(a)super.clickCb(a)end _B(_M,"dispose",1684)end)_R(
"game/modules/smallGame/enterView/panel/finalPanel/factory/EnterViewBaseFactory",function(...)module(...,seeall("lib.Class"),
_PS)_B(_M,"ctor",223,"creatFinalPanel",36)end)_R(
"game/modules/smallGame/enterView/panel/finalPanel/factory/EnterViewFinalFaiFactory",function(...)module(...,_SM
"smallGame.enterView.panel.finalPanel.factory.EnterViewBaseFactory",_PS)_B(_M,"ctor",1208)function getClassMap(a)a.type_panel
[g.smallGameConst.SMALL_GAME_GOFOOD]=g.panelNameConst.enterViewFailedPanel return a.type_panel end _B(_M,"creatFinalPanel",
3520)end)_R("game/modules/smallGame/enterView/panel/finalPanel/factory/EnterViewFinalGuiFactory",function(...)module(...,_SM
"smallGame.enterView.panel.finalPanel.factory.EnterViewBaseFactory",_PS)_B(_M,"ctor",1208)function getClassMap(a)a.type_panel
[g.smallGameConst.SMALL_GAME_GOFOOD]=g.panelNameConst.enterViewGuideFinalPanel return a.type_panel end _B(_M,
"creatFinalPanel",3520)end)_R("game/modules/smallGame/enterView/panel/finalPanel/factory/EnterViewFinalSucFactory",function(
...)module(...,_SM"smallGame.enterView.panel.finalPanel.factory.EnterViewBaseFactory",_PS)_B(_M,"ctor",1208)function
getClassMap(a)a.type_panel[g.smallGameConst.SMALL_GAME_GOFOOD]=g.panelNameConst.enterViewSuccessPanel return a.type_panel end
_B(_M,"creatFinalPanel",3520)end)_R("game/modules/smallGame/goFood/GoFoodProxy",function(...)module(...,_SC"BaseProxy",_PS)
EquipmentStoreConst=_RM"equipmentStore.EquipmentStoreConst"_B(_M,"ins",951,"ctor",223)function essentialData(a)return{g.
mainData.goFoodData}end end)_R("game/modules/smallGame/goFood/components/BgComponent",function(...)module(...,_SU"BaseUI",_PS
)GoFoodProxy=_RM"smallGame.goFood.GoFoodProxy"_B(_M,"createInstance",237)function ctor(a,b)super.ctor(a,b)a.options=b a.
textures=b.backTextures a.index=nil a.proxy=GoFoodProxy:ins()a:_initLayout()end function _initLayout(a)a.component=g.
baseJsonUI:new("UI_gofood_mainbg")a:initWidgetVariables(a.component)a.component:setAnchorPoint(ccp(0.5,0.5))a:addChild(a.
component)end _B(_M,"getBgSizeW",875,"getBgSizeH",874,"adaptBackGround",2,"getIndex",85,"setIndex",2488,"resetTexture",147)
function fixTexture(a)local b=1 if a.index<=0 then local c=math.abs(a.index-1)%(#a.textures)if c==0 then b=1 else b=#a.
textures-c+1 end else b=a.index%(#a.textures)if b==0 then b=#a.textures end end a.Image_bg1:loadTexture(string.format(
"%sgofood/%s.jpg",g.resPathConst.UiSource,a.textures[b]))end _B(_M,"dispose",224)end)_R(
"game/modules/smallGame/goFood/components/BubbleComponent",function(...)module(...,_SU"BaseUI",_PS)GoFoodProxy=_RM
"smallGame.goFood.GoFoodProxy"function ctor(a,b)super.ctor(a)a.proxy=GoFoodProxy:ins()a:initlayout()end _B(_M,
"createInstance",239)function initlayout(a)a.Image_bubble=ImageView:create()a.Image_bubble:setAnchorPoint(ccp(0,0))a.
Image_bubble:setScale(0)a:addChild(a.Image_bubble)end function randomNum(a,b,c,d)if d then math.randomseed(tostring(os.time()
):reverse():sub(1,7))end local e=math.random(b,c)return e end function stopBubbling(a)a.Image_bubble:stopAllActions()a.
Image_bubble:setScale(0)end function runBubbling(a,b,c,d,e)if a.isPlaying then return end a.bubble_tb=b a.playType=c or 1 a.
isRandom=d a.once_index=e or 1 a.cur_index=1 a.isPlaying=false if not next(a.bubble_tb)then return end if a.playType==1 then
a:bubbleRunOnce()elseif a.playType==2 then a:bubbleRunLoopOnce()end end function bubbleRunOnce(a)a.isPlaying=true if a.
isRandom then a.cur_index=a:randomNum(1,#a.bubble_tb,true)else a.cur_index=a.once_index end local b=string.format(
"%sgofood/%s.png",g.resPathConst.UiSource,a.bubble_tb[a.cur_index])a.Image_bubble:loadTexture(b)a:bubbleRunAction()end
function bubbleRunLoopOnce(a)a.isPlaying=true local b=string.format("%sgofood/%s.png",g.resPathConst.UiSource,a.bubble_tb[a.
cur_index])a.Image_bubble:loadTexture(b)a:bubbleRunAction()end function bubbleRunAction(a)a.Image_bubble:stopAllActions()
local b=CCArray:create()local c=CCScaleTo:create(0.3,1)b:addObject(c)local d=CCDelayTime:create(1)b:addObject(d)local e=
CCScaleTo:create(0.2,0)b:addObject(e)local f=CCCallFunc:create(function()a.isPlaying=false if a.palyType==1 then a.isPlaying=
false elseif a.playType==2 then if a.cur_index==#a.bubble_tb then a.isPlaying=false else a.cur_index=(a.cur_index+1)a:
bubbleRunLoopOnce()end end end)b:addObject(f)a.Image_bubble:runAction(CCSequence:create(b))end _B(_M,"dispose",224)end)_R(
"game/modules/smallGame/goFood/components/CountDownComponent",function(...)module(...,_SU"BaseUI",_PS)GoFoodProxy=_RM
"smallGame.goFood.GoFoodProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a,b)super.ctor(a)a.proxy=
GoFoodProxy:ins()a._timeLblAdapterPeriod=nil a.count_down_time=b.time or 3 a.endCb=b.endCb a:initlayout()a:initComponent()end
_B(_M,"createInstance",239)function initlayout(a)a.component=g.baseJsonUI:new("UI_gofood_daojishi")a:initWidgetVariables(a.
component)a:addChild(a.component)a:setSize(a.component:getSize())a.placeLab=Label:create()a.placeLab:setVisible(false)a.
component:addChild(a.placeLab)end function initComponent(a)a:initDefaultEffect()a:initTimer()end _B(_M,"initDefaultEffect",
2931,"initTimer",4247,"startTimer",795,"_lessTimerChangeFuncPeriod",2670,"playAction",5333,"onTimerChangeSwitchTexture",5516,
"playSound",3329)function _lessTimerCompletePeriod(a)a:initDefaultEffect()if a.endCb then a.endCb()end end _B(_M,
"removeTimePeriod",2122,"dispose",999)end)_R("game/modules/smallGame/goFood/components/MonsterComponent",function(...)module(
...,_SU"BaseUI",_PS)GoFoodProxy=_RM"smallGame.goFood.GoFoodProxy"BubbleComponent=_RM
"smallGame.goFood.components.BubbleComponent"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a,b)super.ctor(a)a.
proxy=GoFoodProxy:ins()a.monsterDto=b.monsterDto a.role_size=CCSize(a.monsterDto:getInitModel()[1],a.monsterDto:getInitModel(
)[2])a:initlayout()a:addNoter()end _B(_M,"createInstance",239,"addNoter",2,"removeNoter",2)function initlayout(a)a.component=
g.baseJsonUI:new("UI_gofood_npc")a:initWidgetVariables(a.component)a.component:setAnchorPoint(ccp(0.5,0.5))a:addChild(a.
component)a.component:setSize(a.role_size)a:setSize(a.role_size)a:initComponent()end function initComponent(a)a:updateName()a
:addSpineAni()a:refreshSpine()a:addBubble()end function addSpineAni(a)local b=a.monsterDto.monster_Db.spine1 local c=string.
format("%ssmallGame/goFood/%s.json",g.resPathConst.SpineRes,b)local d=string.format("%ssmallGame/goFood/%s.atlas",g.
resPathConst.SpineRes,b)a.spineSp=g.spineSpriteManager:_getSpineSprite(c,d,1)if a.monsterDto.monster_Db.turn==1 then local e=
a.Panel_spine:getScaleX()if e>0 then a.Panel_spine:setScaleX(-1*e)end end a.Panel_spine:addChild(a.spineSp)a.spineSp:
playAnimation(a.monsterDto.monster_Db.act1,true)end function addBubble(a)a.bubble=BubbleComponent:new()a.Panel_bubble2:
addChild(a.bubble)end _B(_M,"refreshSpine",2703)function updateName(a)if g.isDebug then a.Label_npcname:setText(a.monsterDto.
monster_id)else a.Label_npcname:setVisible(false)end end _B(_M,"getMonsterSize",94)function playNormalAni(a)if a.spineSp then
a.spineSp:playAnimation(a.monsterDto.monster_Db.act1,true)end end function playBlowAni(a)if a.monsterDto.state==g.goFoodConst
.MONSTER_STATE.NORMAL then AudioEngine.playEffectByID(a.monsterDto.monster_Db.sound_monster)if a.spineSp then a.monsterDto.
state=g.goFoodConst.MONSTER_STATE.BLOW a.spineSp:playAnimation(a.monsterDto.monster_Db.act2,false)a.spineSp:addEventListener(
g.spineEventConst.COMPLETE_EVENT,function()a.monsterDto.state=g.goFoodConst.MONSTER_STATE.BLOW_FINISH end)end if a.bubble
then local b=a.monsterDto.monster_Db.bubble local c=g.databaseManager.smallGameConfigReader:getRowById(1)local d=c.
monster_bubble a.bubble:runBubbling(d,1,false,b)end end end function playDieAni(a)a.spineSp:playAnimation(a.monsterDto.
monster_Db.act3,true)sendNotification(g.noteConst.GO_FOOD_ADD_PURSUER)end function dispose(a)a:removeNoter()if a.spineSp then
a.spineSp:dispose()end if a.bubble then a.bubble:dispose()end super.dispose(a)end end)_R(
"game/modules/smallGame/goFood/components/ReduceSpeedMonsterComponent",function(...)module(...,_SU"BaseUI",_PS)GoFoodProxy=
_RM"smallGame.goFood.GoFoodProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a,b)super.ctor(a)a.proxy=
GoFoodProxy:ins()a.monsterDto=b.monsterDto a.role_size=CCSize(a.monsterDto:getInitModel()[1],a.monsterDto:getInitModel()[2])a
:initlayout()a:initComponent()a:addNoter()end _B(_M,"createInstance",239,"addNoter",2,"removeNoter",2)function initlayout(a)a
.component=g.baseJsonUI:new("UI_gofood_trash")a:initWidgetVariables(a.component)a.component:setAnchorPoint(ccp(0.5,0.5))a:
addChild(a.component)a.component:setSize(a.role_size)a:setSize(a.role_size)a:initComponent()end function initComponent(a)a:
updateName()a:addSpineAni()a:refreshSpine()end function addSpineAni(a)local b=a.monsterDto.monster_Db.spine1 local c=string.
format("%ssmallGame/goFood/%s.json",g.resPathConst.SpineRes,b)local d=string.format("%ssmallGame/goFood/%s.atlas",g.
resPathConst.SpineRes,b)a.spineSp=g.spineSpriteManager:_getSpineSprite(c,d,1)if a.monsterDto.monster_Db.turn==1 then a.
spineSp:setFlipY(true)end a.Panel_spine:addChild(a.spineSp)a.spineSp:playAnimation("gofood_nitan",true)end _B(_M,
"refreshSpine",2703)function updateName(a)if g.isDebug then a.Label_trashname:setText(a.monsterDto.monster_id)else a.
Label_trashname:setVisible(false)end end _B(_M,"getMonsterSize",94,"playNormalAni",2)function playBlowAni(a)if a.monsterDto.
state==g.goFoodConst.MONSTER_STATE.NORMAL then AudioEngine.playEffectByID(a.monsterDto.monster_Db.sound_monster)a.monsterDto.
state=g.goFoodConst.MONSTER_STATE.BLOW_FINISH end end _B(_M,"playDieAni",2)function dispose(a)a:removeNoter()if a.spineSp
then a.spineSp:dispose()end super.dispose(a)end end)_R("game/modules/smallGame/goFood/components/RoadComponent",function(...
)module(...,_SU"BaseUI",_PS)GoFoodProxy=_RM"smallGame.goFood.GoFoodProxy"_B(_M,"createInstance",237)function ctor(a,b)super.
ctor(a,b)a.options=b or{}a.textures=a.options.backTextures a.index=nil a.proxy=GoFoodProxy:ins()a:_initLayout()end function
_initLayout(a)a.component=g.baseJsonUI:new("UI_gofood_mainbg_road")a:initWidgetVariables(a.component)a.component:
setAnchorPoint(ccp(0.5,0.5))a:addChild(a.component)end _B(_M,"getBgSizeW",875,"getBgSizeH",874,"adaptBackGround",2,"getIndex"
,85,"setIndex",2488,"resetTexture",147)function fixTexture(a)local b=1 if a.index<=0 then local c=math.abs(a.index-1)%(#a.
textures)if c==0 then b=1 else b=#a.textures-c+1 end else b=a.index%(#a.textures)if b==0 then b=#a.textures end end a.
Image_road:loadTexture(string.format("%sgofood/%s.png",g.resPathConst.UiSource,a.textures[b]))end _B(_M,"dispose",224)end)_R(
"game/modules/smallGame/goFood/components/RoadSideComponent",function(...)module(...,_SU"BaseUI",_PS)GoFoodProxy=_RM
"smallGame.goFood.GoFoodProxy"_B(_M,"createInstance",237)function ctor(a,b)super.ctor(a,b)a.options=b or{}a.textures=a.
options.backTextures a.touchWidth=a.options.touchWidth a.index=nil a.proxy=GoFoodProxy:ins()a:_initLayout()end function
_initLayout(a)a.component=g.baseJsonUI:new("UI_gofood_build")a:initWidgetVariables(a.component)a.component:setAnchorPoint(
ccp(0.5,0.5))a:addChild(a.component)end _B(_M,"getBgSizeW",875,"getBgSizeH",874,"adaptBackGround",2,"getIndex",85)function
setIndex(a,b)if b~=a.index then a.index=b a:resetTexture()a:resetPostion()end end _B(_M,"resetTexture",147)function
fixTexture(a)local b=1 if a.index<=0 then local c=math.abs(a.index-1)%(#a.textures)if c==0 then b=1 else b=#a.textures-c+1
end else b=a.index%(#a.textures)if b==0 then b=#a.textures end end a.Image_roadside1:loadTexture(string.format(
"%sgofood/%s.png",g.resPathConst.UiSource,a.textures[b][1]))a.Image_roadside2:loadTexture(string.format("%sgofood/%s.png",g.
resPathConst.UiSource,a.textures[b][2]))end function resetPostion(a)local b=a.Image_roadside1:getContentSize().width local c=
a.Image_roadside2:getContentSize().width local d=a.component:getContentSize().width a.Image_roadside1:setPositionX(d/2-a.
touchWidth/2)a.Image_roadside2:setPositionX(d/2+a.touchWidth/2)end _B(_M,"dispose",224)end)_R(
"game/modules/smallGame/goFood/components/RoleComponent",function(...)module(...,_SU"BaseUI",_PS)GoFoodProxy=_RM
"smallGame.goFood.GoFoodProxy"BubbleComponent=_RM"smallGame.goFood.components.BubbleComponent"LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"PursuerLayer=_RM"smallGame.goFood.layer.PursuerLayer"function ctor(a,b)super.ctor(a,b)a.heroDto=b.
heroDto a.gate_data=b.gate_data a.role_size=CCSize(a.heroDto.init_size_arr[1],a.heroDto.init_size_arr[2])a.role_cur_size=
CCSize(a.heroDto:getSizeArr()[1],a.heroDto:getSizeArr()[2])a.curSpineIndex=1 a.proxy=GoFoodProxy:ins()a:initlayout()a:
addNoter()end _B(_M,"createInstance",239)function addNoter(a)regNotification(g.noteConst.GO_FOOD_REFRESH_SPEED,a.refreshSpeed
,a)regNotification(g.noteConst.ENTER_VIEW_FIGHT_SUCCESS,a.onFightSuccess,a)regNotification(g.noteConst.
ENTER_VIEW_FIGHT_FAILED,a.onFightFailed,a)end function removeNoter(a)if hasNotification(g.noteConst.GO_FOOD_REFRESH_SPEED,a)
then removeNotification(g.noteConst.GO_FOOD_REFRESH_SPEED,a)end if hasNotification(g.noteConst.ENTER_VIEW_FIGHT_SUCCESS,a)
then removeNotification(g.noteConst.ENTER_VIEW_FIGHT_SUCCESS,a)end if hasNotification(g.noteConst.ENTER_VIEW_FIGHT_FAILED,a)
then removeNotification(g.noteConst.ENTER_VIEW_FIGHT_FAILED,a)end end function initlayout(a)a:setAnchorPoint(ccp(0.5,0.5))a:
setSize(a.role_size)a.component=g.baseJsonUI:new("UI_gofood_player")a.component:setSize(a.role_size)a:initWidgetVariables(a.
component)a:addChild(a.component)a:initComponent()end function initComponent(a)a.Label_test:setVisible(false)a:addSpineAni()a
:changeSpine()a:addBubble()a:refreshBubble()a:addPursuerLayer()end function addBubble(a)a.bubble=BubbleComponent:new()a.
Panel_bubble1:addChild(a.bubble)end function addPursuerLayer(a)a.pursuerLayer=PursuerLayer:new({gate_data=a.gate_data})a:
addChild(a.pursuerLayer)a:refreshPursuerLayerPos()end function refreshPursuerLayerPos(a)local b=100 local c=a.pursuerLayer.
component:getContentSize()a.pursuerLayer:setPositionY((a.role_size.height-a.role_cur_size.height)/2-b)a.pursuerLayer:
setPositionX(-c.width/2+a.role_cur_size.width/2)end function refreshBubble(a)local b,c=a.Panel_bubble1:getPosition()a.
Panel_bubble1:setPositionY(156+(a.role_cur_size.height-a.role_size.height)/2)a.Panel_bubble1:setPositionX(103+(a.
role_cur_size.width-a.role_size.width)/2)end function refreshSpine(a)a.Panel_spine:setPositionY((a.role_size.height-a.
role_cur_size.height)/2)a.Panel_spine:setPositionX(a.role_cur_size.width/2)a.spineSp:setScale(a.heroDto:getSpineSca())end
function changeSpine(a)local b=a.gate_data:getModelLevel1()local c=a.gate_data:getModelLevel2()local d=a.heroDto:getSizeArr()
local e=1 if d[1]>=c[1]then e=3 elseif d[1]>=b[1]then e=2 end a.spineList[a.curSpineIndex]:setVisible(false)a.curSpineIndex=(
(e>a.curSpineIndex)and{e}or{a.curSpineIndex})[1]a.spineSp=a.spineList[a.curSpineIndex]a.spineList[a.curSpineIndex]:
setVisible(true)a:refreshSpine()end function addSpineAni(a)a.spineList={}for b=1,3 do local c=a.heroDto.hero_Db["spine"..b]
local d=a:createSpine(c)d:setVisible(false)table.insert(a.spineList,d)end end function createSpine(a,b)local c=string.format(
"%ssmallGame/goFood/%s.json",g.resPathConst.SpineRes,b)local d=string.format("%ssmallGame/goFood/%s.atlas",g.resPathConst.
SpineRes,b)local e=g.spineSpriteManager:_getSpineSprite(c,d,1)a.Panel_spine:addChild(e)e:playAnimation(a.heroDto.hero_Db.
mact5,true)return e end function playNormalAni(a)if a.spineSp then a.spineSp:playAnimation(a.heroDto.hero_Db.mact1,true)end
end function playBlowAni(a,b)if a.spineSp then a.heroDto.state=g.goFoodConst.HERO_STATE.BLOW AudioEngine.playEffectByID(a.
heroDto.hero_Db.sound_eat)if b then a.spineSp:playAnimation(a.heroDto.hero_Db.mact2,false)a.spineSp:addEventListener(g.
spineEventConst.COMPLETE_EVENT,function()a:changeSpine()a.spineSp:playAnimation(a.heroDto.hero_Db.mact1,true)a.heroDto.state=
g.goFoodConst.HERO_STATE.NORMAL end)else a.spineSp:playAnimation(a.heroDto.hero_Db.mact3,false)a.spineSp:addEventListener(g.
spineEventConst.COMPLETE_EVENT,function()a:changeSpine()a.spineSp:playAnimation(a.heroDto.hero_Db.mact1,true)a.heroDto.state=
g.goFoodConst.HERO_STATE.NORMAL end)end end if a.bubble then local c=a.heroDto.hero_Db.bubble local d=g.databaseManager.
smallGameConfigReader:getRowById(1)local e=d.main_bubble a.bubble:runBubbling(e,1,true)end end _B(_M,"playrBlowReduceNode",2)
function onFightSuccess(a)a.pursuerLayer:onFightSuccess(function()if a.spineSp then AudioEngine.playEffectByID(a.heroDto.
hero_Db.sound_win)a.spineSp:playAnimation(a.heroDto.hero_Db.mact4,true)end end)end function onFightFailed(a)a.pursuerLayer:
onFightFailed(function()a.spineSp:setVisible(false)a:addFightFailedSpine()end)end function addFightFailedSpine(a)AudioEngine.
playEffectByID(a.heroDto.hero_Db.sound_lose)local b="gofood_zhujue_lose"local c=string.format("%ssmallGame/goFood/%s.json",g.
resPathConst.SpineRes,b)local d=string.format("%ssmallGame/goFood/%s.atlas",g.resPathConst.SpineRes,b)a.failed_spineSp=g.
spineSpriteManager:_getSpineSprite(c,d,1)a.Panel_spine:addChild(a.failed_spineSp)a.failed_spineSp:playAnimation(
"gofood_zhujue_lose",true)end function refreshRoleSize(a,b,c)a.role_cur_size=CCSize(b,c)a.component:setSize(a.role_cur_size)a
:setSize(a.role_cur_size)a.Panel_duibi:setAnchorPoint(ccp(0.5,0.5))a.Panel_duibi:setPosition(ccp(a.role_cur_size.width/2,a.
role_cur_size.height/2))a:refreshSpine()a:refreshBubble()a:refreshPursuerLayerPos()end function refreshSpeed(a,b)local c=b.
data.speed if g.isDebug then if a.Label_test then a.Label_test:setVisible(true)a.Label_test:setText(c)end else if a.
Label_test then a.Label_test:setVisible(false)end end end _B(_M,"getRoleInitSize",94)function getRoleSize(a)return a.
role_cur_size end function ReNamedispose(a)a:removeNoter()AudioEngine.stopEffectByID(a.heroDto.hero_Db.sound_lose)AudioEngine
.stopEffectByID(a.heroDto.hero_Db.sound_win)for b,c in ipairs(a.spineList)do if c then c:dispose()end end if a.bubble then a.
bubble:dispose()end if a.failed_spineSp then a.failed_spineSp:dispose()end if a.pursuerLayer then a.pursuerLayer:dispose()end
super.dispose(a)end end)_R("game/modules/smallGame/goFood/components/ScoreComponent",function(...)module(...,_SU"BaseUI",_PS)
GoFoodProxy=_RM"smallGame.goFood.GoFoodProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a,b)super.ctor(a)a.
proxy=GoFoodProxy:ins()a._timeLblAdapterPeriod=nil a:initlayout()a:initComponent()a:addNoter()end _B(_M,"createInstance",239,
"addNoter",2,"removeNoter",2)function initlayout(a)a.component=g.baseJsonUI:new("UI_gofood_score")a:initWidgetVariables(a.
component)a:addChild(a.component)end function initComponent(a)a.Label_score:setText("0")end function setScore(a,b)a.
Label_score:setText(b)end _B(_M,"dispose",994)end)_R("game/modules/smallGame/goFood/components/TimeLineComponent",function(
...)module(...,_SU"BaseUI",_PS)GoFoodProxy=_RM"smallGame.goFood.GoFoodProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)super.ctor(a)a.proxy=GoFoodProxy:ins()a._timeLblAdapterPeriod=nil a.time=b.time or 60 a.endCb=b.endCb a:
initlayout()a:initComponent()end _B(_M,"createInstance",239)function initlayout(a)a.component=g.baseJsonUI:new(
"UI_gofood_time")a:initWidgetVariables(a.component)a:addChild(a.component)end function initComponent(a)a:initTimeLb()a:
initTimer()end function initTimeLb(a)a.Label_time:setText(g.timeUtil:getDayTimeStringBySecond(a.time,true))end function
initTimer(a)a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()a._timeLblAdapterPeriod:regInfo(a.Label_time,a.
_lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)end function startTimeLine(a)a._timeLblAdapterPeriod:setLessTime(a.
time)end function stopTimeLine(a)a:removeTimePeriod()end _B(_M,"_lessTimerChangeFuncPeriod",1612)function
_lessTimerCompletePeriod(a)if a.endCb then a.endCb()end end _B(_M,"removeTimePeriod",2122,"dispose",999)end)_R(
"game/modules/smallGame/goFood/dto/GoFoodGateDto",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",950)function
initData(a,b)a.gate_id=b.gate_id a.gate_Db=g.databaseManager.goFoodReader:getRowById(a.gate_id)a.map_Db=g.databaseManager.
goFoodMapReader:getRowById(a.gate_Db.map)a.cur_speed=a.gate_Db.basespeed a.remain_frame_time=a.gate_Db.time*60 a.score=0 end
function getRemainFrameTime(a)return a.remain_frame_time end function setRemainFrameTime(a,b)a.remain_frame_time=b end
function getGateTime(a)return a.gate_Db.time end function getMapDb(a)return a.map_Db end function getBgTextures(a)return a.
gate_Db.bg_pic end function getRoadTextures(a)return a.gate_Db.road_pic end function getRoadSideTextures(a)return a.gate_Db.
bg_build end _B(_M,"getScore",95)function setScore(a,b)a.score=b end function getSpeed(a)return a.cur_speed end function
setSpeed(a,b)a.cur_speed=b end function getSpeedDown(a)return a.gate_Db.speeddown end function getModelDown(a)return a.
gate_Db.modeldown end function getModelLevel1(a)return a.gate_Db.model2 end function getModelLevel2(a)return a.gate_Db.model3
end function getMaxSpeed(a)return a.gate_Db.max_speed end function getDangerSpeed(a)return a.gate_Db.dangerspeed end function
getSafeSpeed(a)return a.gate_Db.safespeed end function getFailSpeed(a)return a.gate_Db.failspeed end function
getMaxModelSizeArr(a)return a.gate_Db.max_model end function checkFailed(a)local b=a:getSpeed()if b<=a:getFailSpeed()then
return true end end function reset(a)a.cur_speed=a.gate_Db.basespeed a.score=0 a.remain_frame_time=a.gate_Db.time*60 end end
)_R("game/modules/smallGame/goFood/dto/HeroDto",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",950)function
initData(a,b)a.hero_id=b.hero_Db.id a.hero_Db=b.hero_Db a.init_size_arr={a.hero_Db.model1[1],a.hero_Db.model1[2]}a.
cur_size_arr={a.hero_Db.model1[1],a.hero_Db.model1[2]}a.state=g.goFoodConst.MONSTER_STATE.NORMAL end function getSizeArr(a)
return a.cur_size_arr end function setSizeArr(a,b,c)a.cur_size_arr[1]=b a.cur_size_arr[2]=c end function getSpineSca(a)local
b=a.cur_size_arr[1]/a.init_size_arr[1]local c=a.cur_size_arr[2]/a.init_size_arr[2]return b end end)_R(
"game/modules/smallGame/goFood/dto/MonsterDto",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",950)function
initData(a,b)a.monster_id=b.monster_Db.id a.map_num=b.map_num a.monster_pos=b.real_pos a.monster_Db=b.monster_Db a.state=g.
goFoodConst.MONSTER_STATE.NORMAL end function getType(a)return a.monster_Db.type end function getRealPos(a)return a.
monster_pos end function getInitModel(a)local b={a.monster_Db.model[1],a.monster_Db.model[2]}return b end function
getModelUp(a)return a.monster_Db.model_change end function getSpeedUp(a)return a.monster_Db.speed_change end function
getScore(a)return a.monster_Db.score end end)_R("game/modules/smallGame/goFood/goFoodBT/AddSpeedMonsterBT",function(...
)module(...,_SM"smallGame.behaviorTree.BTTree",_PS)BTPrioritySelectorNode=_RM
"smallGame.behaviorTree.node.composites.BTPrioritySelectorNode"NormalNode=_RM
"smallGame.goFood.goFoodBT.monsterBTNode.NormalNode"BlowNode=_RM"smallGame.goFood.goFoodBT.monsterBTNode.BlowNode"DieNode=_RM
"smallGame.goFood.goFoodBT.monsterBTNode.DieNode"MonsterEnterPrecondition=_RM
"smallGame.goFood.goFoodBT.monsterBTNode.precondition.MonsterEnterPrecondition"function createTree(a)a._root=
BTPrioritySelectorNode:new("root")a._root:setPrecondition(MonsterEnterPrecondition:new())local b=DieNode:new("die")local c=
BlowNode:new("blow")local d=NormalNode:new("normal")a._root:addChildNode(b)a._root:addChildNode(c)a._root:addChildNode(d)end
end)_R("game/modules/smallGame/goFood/goFoodBT/GoFoodHeroBT",function(...)module(...,_SM"smallGame.behaviorTree.BTTree",_PS)
BTParallelNode=_RM"smallGame.behaviorTree.node.composites.BTParallelNode"BTPrioritySelectorNode=_RM
"smallGame.behaviorTree.node.composites.BTPrioritySelectorNode"ZorderNode=_RM
"smallGame.goFood.goFoodBT.heroBTNode.ZorderNode"ReduceNode=_RM"smallGame.goFood.goFoodBT.heroBTNode.ReduceNode"NormalNode=
_RM"smallGame.goFood.goFoodBT.heroBTNode.NormalNode"BlowNode=_RM"smallGame.goFood.goFoodBT.heroBTNode.BlowNode"function
createTree(a)a._root=BTParallelNode:new("root")a._root:setParallelCondition(BTParallelNode.CONDITION_AND)local b=ZorderNode:
new("zorder")local c=ReduceNode:new("reduce")local d=BTPrioritySelectorNode:new("root")local e=BlowNode:new("blow")local f=
NormalNode:new("normal")d:addChildNode(e)d:addChildNode(f)a._root:addChildNode(b)a._root:addChildNode(c)a._root:addChildNode(
d)end end)_A("game/modules/smallGame/goFood/goFoodBT/ReduceSpeedMonsterBT",
"game/modules/smallGame/goFood/goFoodBT/AddSpeedMonsterBT")_R("game/modules/smallGame/goFood/goFoodBT/data/HeroParamData",
function(...)module(...,_SM"smallGame.behaviorTree.BTParamData",_PS)function ctor(a,b)super.ctor(a,b)a.monsterRoles=b.
monsterRoles a.gateDto=b.gateDto a.heroDto=b.heroDto a.heroSp=b.heroSp a.hero_ani_type=g.goFoodConst.HERO_HITANI_TYPE.NONE
end function toString(a)return"HeroParamData"end function updateZorder(a)local b=a:getInScreenMonsterRole()local c=5000 for d
,e in ipairs(b)do local f=e.sprite local h=f:getParent()local i=f:getParent():convertToWorldSpace(ccp(f:getPosition()))local
j=e.data.monsterDto:getInitModel()local k=a:checkZorder(i.x,i.y)local l=f:getZOrder()if k and e.data.monsterDto:getType()==g.
goFoodConst.MONSTER_TYPE.ACC_MONSTER_1 then l=c-d elseif e.data.monsterDto:getType()==g.goFoodConst.MONSTER_TYPE.
DEC_MONSTER_2 then end f:setZOrder(l)end end function checkZorder(a,b,c)local d=a.heroSp:getParent():convertToWorldSpace(ccp(
a.heroSp:getPosition()))local e=a.heroSp:getRoleSize()local f=false if c<d.y-e.height/2 then f=true end return f end function
checkHit(a)local b=a:getInScreenMonsterRole()local c={}local d={}local e=false for f,h in ipairs(b)do local i=h.sprite local
j=i:getParent():convertToWorldSpace(ccp(i:getPosition()))local k=h.data.monsterDto:getInitModel()local l=a:isRectOutRect(j.x,
j.y,k[1],k[2])local m=h.data.monsterDto.state==g.goFoodConst.MONSTER_STATE.NORMAL if l and m then table.insert(c,h)table.
insert(d,j)end end if#c>0 then e=true end a:updateHitAniType(c,d)return e end function updateHitAniType(a,b,c)a.hero_ani_type
=g.goFoodConst.HERO_HITANI_TYPE.NONE for d,e in ipairs(b)do local f=e.sprite if e.data.monsterDto:getType()==g.goFoodConst.
MONSTER_TYPE.ACC_MONSTER_1 then local h=c[d]a.hero_ani_type=a:checkHitAbout(h.x)break elseif e.data.monsterDto:getType()==g.
goFoodConst.MONSTER_TYPE.ACC_MONSTER_2 then a.hero_ani_type=g.goFoodConst.HERO_HITANI_TYPE.NONE end end end function
getCurHitAbout(a)return a.hero_ani_type end function getInScreenMonsterRole(a)local b=CCEGLView:sharedOpenGLView():
getDesignResolutionSize()local c={}for d,e in ipairs(a.monsterRoles)do local f=e.sprite local g=f:getParent():
convertToWorldSpace(ccp(f:getPosition()))local h=e.data.monsterDto:getInitModel()local i,j=h[1],h[2]local k=-j/2-100 local l=
b.height+j/2+100 local m=g.y<=l local n=g.y>=k if m and n then table.insert(c,e)end end return c end function checkHitAbout(a
,b)local c=a.heroSp:getParent():convertToWorldSpace(ccp(a.heroSp:getPosition()))local d=g.goFoodConst.HERO_HITANI_TYPE.NONE
if c.x>=b then d=g.goFoodConst.HERO_HITANI_TYPE.LEFT_EAT elseif c.x<b then d=g.goFoodConst.HERO_HITANI_TYPE.RIGHT_EAT end
return d end function isPointOutRect(a,b,c)local d=a.heroSp:getParent()local e=a.heroSp:getParent():convertToWorldSpace(ccp(a
.heroSp:getPosition()))local f=a.heroSp:getRoleSize()local g={}g.x1=e.x-f.width/2 g.x2=e.x+f.width/2 g.y1=e.y-f.height/2 g.y2
=e.y+f.height/2 local h=g.x1<b and g.x2>b and g.y1<c and g.y2>c return h end function isRectOutRect(a,b,c,d,e)local f=a.
heroSp:getParent():convertToWorldSpace(ccp(a.heroSp:getPosition()))local g=a.heroSp:getRoleSize()local h={}h.x1=f.x-g.width/2
-d/2 h.x2=f.x+g.width/2+d/2 h.y1=f.y-g.height/2-e/2 h.y2=f.y+g.height/2+e/2 local i=h.x1<=b and h.x2>=b and h.y1<=c and h.y2
>=c return i end function updateCurSpeed(a)local b=a.gateDto:getMaxSpeed()local c=a.gateDto:getFailSpeed()local d=a.gateDto:
getSpeed()-a.gateDto:getSpeedDown()if d>b then d=b end if d<c then d=c end a.gateDto:setSpeed(d)if g.isDebug then Logger.
showInfo("========================当前速度:%s",d)sendNotification(g.noteConst.GO_FOOD_REFRESH_SPEED,{speed=d})end end
function updateCurSize(a)local b=a.gateDto:getModelDown()local c=a.gateDto:getMaxModelSizeArr()local d=a.heroDto:getSizeArr()
local e,f=d[1]-b[1],d[2]-b[2]if e>c[1]then e=c[1]end if f>c[2]then f=c[2]end a.heroDto:setSizeArr(e,f)a.heroSp:
refreshRoleSize(e,f)end end)_R("game/modules/smallGame/goFood/goFoodBT/data/MonsterParamData",function(...)module(...,_SM
"smallGame.behaviorTree.BTParamData",_PS)_B(_M,"ctor",4508)function toString(a)return"MonsterParamData"end function
isFadeInScreen(a)local b=CCEGLView:sharedOpenGLView():getDesignResolutionSize()local c=a.monsterSp:getParent():
convertToWorldSpace(ccp(a.monsterSp:getPosition()))local d=a.monsterSp:getMonsterSize()local e=c.y<=b.height+d.height/2+100
local f=c.y>=-d.height/2-100 return e and f end _B(_M,"isFadeOutScreen",5046,"getMonsterState",2,"checkHit",6785,
"isPointOutRect",7354,"isRectOutRect",7561)function updateCurSpeed(a)local b=a.gateDto:getMaxSpeed()local c=a.gateDto:
getFailSpeed()local d=a.gateDto:getSpeed()+a.monsterDto:getSpeedUp()if d>b then d=b end if d<c then d=c end a.gateDto:
setSpeed(d)if g.isDebug then Logger.showInfo("========================当前速度:%s",d)sendNotification(g.noteConst.
GO_FOOD_REFRESH_SPEED,{speed=d})end end function updateCurSize(a)local b=a.monsterDto:getModelUp()local c=a.gateDto:
getMaxModelSizeArr()for d,e in ipairs(a.heroRoles)do local f=e.data.heroDto:getSizeArr()local g,h=f[1]+b[1],f[2]+b[2]if g>c[1
]then g=c[1]end if h>c[2]then h=c[2]end e.data.heroDto:setSizeArr(g,h)e.sprite:refreshRoleSize(g,h)end end function
updateScore(a)local b=a.gateDto:getScore()+a.monsterDto:getScore()a.gateDto:setScore(b)sendNotification(g.noteConst.
GO_FOOD_SET_SCORE)end end)_R("game/modules/smallGame/goFood/goFoodBT/data/ReduceSpeedMonsterParamData",function(...)module(
...,_SM"smallGame.behaviorTree.BTParamData",_PS)_B(_M,"ctor",4508)function toString(a)return"MonsterParamData"end function
isFadeInScreen(a)local b=CCEGLView:sharedOpenGLView():getDesignResolutionSize()local c=a.monsterSp:getParent():
convertToWorldSpace(ccp(a.monsterSp:getPosition()))local d=a.monsterSp:getMonsterSize()return c.y-d.height/2<b.height+300 end
_B(_M,"isFadeOutScreen",5046,"getMonsterState",2,"checkHit",6785,"isPointOutRect",7354,"isRectOutRect",7561)function
updateCurSpeed(a)local b=a.gateDto:getMaxSpeed()local c=a.gateDto:getFailSpeed()local d=a.gateDto:getSpeed()-a.monsterDto:
getSpeedUp()if d>b then d=b end if d<c then d=c end a.gateDto:setSpeed(d)if g.isDebug then Logger.showInfo(
"========================当前速度:%s",d)sendNotification(g.noteConst.GO_FOOD_REFRESH_SPEED,{speed=d})end end function
updateCurSize(a)local b=a.monsterDto:getModelUp()local c=a.gateDto:getMaxModelSizeArr()for d,e in ipairs(a.heroRoles)do local
f=e.data.heroDto:getSizeArr()local g,h=f[1]-b[1],f[2]-b[2]if g>c[1]then g=c[1]end if h>c[2]then h=c[2]end e.data.heroDto:
setSizeArr(g,h)e.sprite:refreshRoleSize(g,h)end end _B(_M,"updateScore",2)end)_R(
"game/modules/smallGame/goFood/goFoodBT/heroBTNode/BlowNode",function(...)module(...,_SM
"smallGame.behaviorTree.node.composites.BTTerminalNode",_PS)_B(_M,"ctor",944)function _doEvaluate(a,b)local c,d=b:checkHit()
return c end _B(_M,"_enter",36)function _execute(a,b)local c=b:getCurHitAbout()if c==g.goFoodConst.HERO_HITANI_TYPE.LEFT_EAT
then b.heroSp:playBlowAni(true)elseif c==g.goFoodConst.HERO_HITANI_TYPE.RIGHT_EAT then b.heroSp:playBlowAni(false)else b.
heroSp:playrBlowReduceNode()end return BTConst.BT_RUNING_EXECUTING end end)_R(
"game/modules/smallGame/goFood/goFoodBT/heroBTNode/NormalNode",function(...)module(...,_SM
"smallGame.behaviorTree.node.composites.BTTerminalNode",_PS)_B(_M,"ctor",944)function _doEvaluate(a,b)local c=b.heroDto.state
==g.goFoodConst.HERO_STATE.NORMAL return c end function _execute(a,b)b.heroSp:playNormalAni()return BTConst.
BT_RUNING_EXECUTING end end)_R("game/modules/smallGame/goFood/goFoodBT/heroBTNode/ReduceNode",function(...)module(...,_SM
"smallGame.behaviorTree.node.composites.BTTerminalNode",_PS)_B(_M,"ctor",944)function _execute(a,b)b:updateCurSpeed()b:
updateCurSize()return BTConst.BT_RUNING_EXECUTING end end)_R("game/modules/smallGame/goFood/goFoodBT/heroBTNode/ZorderNode",
function(...)module(...,_SM"smallGame.behaviorTree.node.composites.BTTerminalNode",_PS)_B(_M,"ctor",944)function _execute(a,b
)b:updateZorder()return BTConst.BT_RUNING_EXECUTING end end)_R(
"game/modules/smallGame/goFood/goFoodBT/monsterBTNode/BlowNode",function(...)module(...,_SM
"smallGame.behaviorTree.node.composites.BTTerminalNode",_PS)_B(_M,"ctor",944)function _doEvaluate(a,b)local c=b.monsterDto.
state==g.goFoodConst.MONSTER_STATE.NORMAL local d=b:checkHit()return c and d end function _execute(a,b)b.monsterSp:
playBlowAni()b:updateCurSpeed()b:updateCurSize()b:updateScore()return BTConst.BT_RUNING_EXECUTING end end)_R(
"game/modules/smallGame/goFood/goFoodBT/monsterBTNode/DieNode",function(...)module(...,_SM
"smallGame.behaviorTree.node.composites.BTTerminalNode",_PS)_B(_M,"ctor",944)function _doEvaluate(a,b)return b.monsterDto.
state==g.goFoodConst.MONSTER_STATE.BLOW_FINISH end function _execute(a,b)b.monsterSp:playDieAni()b.monsterDto.state=g.
goFoodConst.MONSTER_STATE.DIE return BTConst.BT_RUNING_EXECUTING end end)_R(
"game/modules/smallGame/goFood/goFoodBT/monsterBTNode/NormalNode",function(...)module(...,_SM
"smallGame.behaviorTree.node.composites.BTTerminalNode",_PS)_B(_M,"ctor",944)function _doEvaluate(a,b)local c=b.monsterDto.
state==g.goFoodConst.MONSTER_STATE.NORMAL return c end _B(_M,"_enter",36)function _execute(a,b)b.monsterSp:playNormalAni()
return BTConst.BT_RUNING_EXECUTING end end)_R(
"game/modules/smallGame/goFood/goFoodBT/monsterBTNode/precondition/MonsterEnterPrecondition",function(...)module(...,_SM
"smallGame.behaviorTree.node.BTNodePrecondition",_PS)function _doEvaluate(a,b)local c=not b:isFadeOutScreen()local d=b:
isFadeInScreen()local e=b.monsterDto.state~=g.goFoodConst.MONSTER_STATE.DIE return c and d and e end end)_R(
"game/modules/smallGame/goFood/layer/BgLayer",function(...)module(...,_SM"smallGame.camera.BaseCameraChildLayer",_PS)
BgComponent=_RM"smallGame.goFood.components.BgComponent"function ctor(a,b)a.options=b or{}a.gateDto=a.options.gateDto super.
ctor(a,b)a:_init()a:_initShowInfo()a:_initAudio()end _B(_M,"_createLayer",237)function _getGoFoodBG(a)local b=a.gateDto:
getBgTextures()return b end function _init(a)a.backTextures=a:_getGoFoodBG()a._designSize=CCEGLView:sharedOpenGLView():
getDesignResolutionSize()a.screen_bottomm_bound=-a._designSize.height/2-100 a.screen_top_bound=a._designSize.height/2+500 a.
bg_list={}a.bg_pool={}a.bg_index=0 a.init_bg_num=a.options.init_bg_num or 3 a.backSp_start_speed=a.options.backSp_start_speed
or 10 a.backSp_cur_speed=a.backSp_start_speed a:_createSp()end function _createSp(a)a._backSp=a:_createLayer()a:addChild(a.
_backSp)end function _initShowInfo(a)a:initBgCptList()end _B(_M,"_initAudio",2)function startMoveBg(a)a:_bgMove(a._backSp,a.
backSp_cur_speed)a:_checkAppendBgCpt(a.bg_pool,a.bg_list)end function _bgMove(a,b,c)local d,e=b:getPosition()b:setPosition(
ccp(d,e-c))end function _createBgCpt(a,b,c)local d if#b>0 then d=b[1]table.remove(b,1)else local e={backTextures=a.
backTextures}d=BgComponent:new(e)a._backSp:addChild(d)end return d end function initBgCptList(a)for b=1,a.init_bg_num do
local c=a:_createBgCpt(a.bg_pool,a.bg_list)a.bg_index=a.bg_index+1 local d=c:getBgSizeH()*(#a.bg_list)c:setIndex(a.bg_index)c
:setPosition(ccp(0,d))table.insert(a.bg_list,c)end end function getBgInfo(a,b)local c={}c.pos=ccp(b:getPosition())c.bg_parent
=b:getParent()c.bg_world_pos=b:getParent():convertToWorldSpace(ccp(b:getPosition()))return c end function addToPool(a,b,c,d)
if d then table.insert(b,c[#c])table.remove(c,#c)else table.insert(b,c[1])table.remove(c,1)end end function
_checkAppendBgCpt(a,b,c)local d,e=c[1],c[#c]if not d or not e then a:appendBgCpt(b,c)return end local f,g=a:getBgInfo(d),a:
getBgInfo(e)if a.backSp_cur_speed>0 then if f.bg_world_pos.y+d:getBgSizeH()/2<a.screen_bottomm_bound then a:addToPool(b,c)end
if g.bg_world_pos.y+e:getBgSizeH()/2<a.screen_top_bound then a:appendBgCpt(b,c)end elseif a.backSp_cur_speed<0 then if f.
bg_world_pos.y-d:getBgSizeH()/2>a.screen_bottomm_bound then a:appendBgCpt(b,c,true)end if g.bg_world_pos.y-e:getBgSizeH()/2>a
.screen_top_bound then a:addToPool(b,c,true)end end end function appendBgCpt(a,b,c,d)local e=a:_createBgCpt(b,c)if d then
local f=c[1]local g=f:getPositionY()-e:getBgSizeH()e:setIndex(f:getIndex()-1)e:setPosition(ccp(0,g))table.insert(c,1,e)else a
.bg_index=a.bg_index+1 local h=c[#c]local i=h:getPositionY()+e:getBgSizeH()e:setIndex(h:getIndex()+1)e:setPosition(ccp(0,i))
table.insert(c,e)end end function setBackSpSpeed(a,b)a.backSp_cur_speed=b end function onCameraPosChange(a,b,c)a:
_checkAppendBgCpt(a.bg_pool,a.bg_list)end _B(_M,"resetAudio",128)function resetBG(a,b)a:clearAll()a:_initShowInfo()a:
resetAudio()end function stopBGMove(a)a:setBackSpSpeed(0)end function clearAll(a)if a._tickerID then g.timerManager:
removeFrameFunc(a._tickerID)a._tickerID=nil end if a._backSp then a._backSp:removeAllChildrenWithCleanup(true)a._backSp=nil
end end function dispose(a)a:clearAll()super.dispose(a)end end)_R("game/modules/smallGame/goFood/layer/FrontLayer",function(
...)module(...,_SM"smallGame.camera.BaseCameraChildLayer",_PS)FRONT_LAYER_BG=-100 function ctor(a,b)super.ctor(a,b)a.options=
b a:_initData()a:_initShowInfo()a:_initAudio()end _B(_M,"_createLayer",237)function _getGoFoodBG()local a=g.databaseManager.
goFoodConfigReader:getAllDbData()local b=a[1].bg_pic return b end function _initData(a)a._frontBgSp=a:_createLayer()a:
addChild(a._frontBgSp)end function _initShowInfo(a)a:initBgCptList()end _B(_M,"_initAudio",2,"_createBgCpt",103,
"initBgCptList",2)function onCameraPosChange(a,b,c)a:_updateFrontBg(c)end function _updateFrontBg(a,b)a:setPositionY(b)end
_B(_M,"resetAudio",128,"dispose",3069)end)_R("game/modules/smallGame/goFood/layer/Monster2Layer",function(...)module(...,_SM
"smallGame.camera.BaseCameraChildLayer",_PS)TouchLayer=_RM"smallGame.goFood.layer.Touch2Layer"HeroDto=_RM
"smallGame.goFood.dto.HeroDto"RoleComponent=_RM"smallGame.goFood.components.RoleComponent"HeroRole=_RM
"smallGame.goFood.logic.objects.HeroRole"MonsterDtoFactory=_RM"smallGame.goFood.manager.MonsterDtoFactory"MonsterCptFactory=
_RM"smallGame.goFood.manager.MonsterCptFactory"MonsterRoleFactory=_RM"smallGame.goFood.manager.MonsterRoleFactory"
FRONT_LAYER_BG=-100 function ctor(a,b)super.ctor(a,b)a.options=b a.gate_data=b.gate_data a.limitWidth=b.touchWidth a.
_designSize=CCEGLView:sharedOpenGLView():getDesignResolutionSize()a.monsterRole_list={}a.monsterDto_list={}a.monsterSp_list={
}a.heroRole_list={}a.heroDto_list={}a.heroSp_list={}a.all_monsterDto_list={}local c=g.mainData.enterViewData:getGateDataById(
a.gate_data.gate_id):getIsAdopt()a.isPlayGuideAni=(a.gate_data.gate_id==1 and not c)local d=g.mainData.enterViewData:
getGateDataById(a.gate_data.gate_id):getIsAdopt()a.isPlayGuideAni=(a.gate_data.gate_id==1 and not d)a:_initLayer()end
function _initLayer(a)a._monsterLayer=CCLayerColor:create(ccc4(134,151,255,0),a.limitWidth,a._designSize.height)a.
_monsterLayer:ignoreAnchorPointForPosition(false)a._monsterLayer:setAnchorPoint(0.5,0.5)a:addChild(a._monsterLayer)a:
initMonsterDto()a:_addRole()a:_addMonster()a:_addTouchLayer()if a.isPlayGuideAni then a:_addGuideAni()end end function
_addRole(a)local b=g.databaseManager.goFoodHeroReader:getRowById(1)local c={}c.hero_Db=b local d=HeroDto:new()d:initData(c)a.
_roleCpt=RoleComponent:new({heroDto=d,gate_data=a.gate_data})local e=a._monsterLayer:getContentSize().width/2 local f=(a.
_designSize.height/2*2/5)a._roleCpt:setPosition(ccp(e,f))a._monsterLayer:addChild(a._roleCpt)a._roleCpt:setZOrder(0)local h={
}h.gateDto=a.gate_data h.heroDto=d h.heroSp=a._roleCpt h.monsterRoles=a.monsterRole_list local i=HeroRole:new()i:setData(h,a.
_roleCpt)table.insert(a.heroDto_list,d)table.insert(a.heroSp_list,a._roleCpt)table.insert(a.heroRole_list,i)end function
initMonsterDto(a)local b=a.gate_data:getMapDb()for c=1,b.map_num do local d=b["map"..c]if d then for e,f in ipairs(d)do local
h=g.databaseManager.goFoodMonsterReader:getRowById(f)local i=MonsterDtoFactory:new({monster_id=f,map_num=c}):createMonster(h.
type)table.insert(a.all_monsterDto_list,i)end end end end function _addMonster(a)for b=1,10 do a:createMonster(a.
all_monsterDto_list[b])end end function createMonster(a,b)local c=MonsterCptFactory:new({monsterDto=b,parent=a._monsterLayer}
):createMonster(b:getType())c:setPosition(b:getRealPos())a._monsterLayer:addChild(c)local d=#a.monsterRole_list local e=-1 if
b:getType()==g.goFoodConst.MONSTER_TYPE.ACC_MONSTER_1 then e=-1-d elseif b:getType()==g.goFoodConst.MONSTER_TYPE.
DEC_MONSTER_2 then e=-5000-d end c:setZOrder(e)local f={}f.gateDto=a.gate_data f.monsterDto=b f.monsterSp=c f.heroRoles=a.
heroRole_list local h=MonsterRoleFactory:new({paramData=f,monsterCpt=c})local i=h:createMonster(b:getType())table.insert(a.
monsterDto_list,b)table.insert(a.monsterSp_list,c)table.insert(a.monsterRole_list,i)end function createTouchSp(a)local b=a.
_designSize.height/g.config.design_h a.touchSp=CCLayerColor:create(ccc4(134,151,127,0),a._designSize.width/b,a._designSize.
height/b)a.touchSp:ignoreAnchorPointForPosition(false)a.touchSp:setAnchorPoint(0.5,0.5)a.touchSp:setPosition(ccp(0,0))a.
_monsterLayer:addChild(a.touchSp)end function _addTouchLayer(a)local b=function()if a.isPlayGuideAni then local b=CCArray:
create()local c=CCFadeOut:create(1)b:addObject(c)local d=CCCallFunc:create(function()a.isPlayGuideAni=false if a.guide_spine
then a.guide_spine:dispose()end end)b:addObject(d)a.guide_spine:runAction(CCSequence:create(b))end end a._touchLayer=
TouchLayer:new({limitWidth=a.limitWidth,moveCb=b})a:addChild(a._touchLayer)end function _addGuideAni(a)local b=g.
databaseManager.smallGameConfigReader:getRowById(1)local c=b.small_game_guide local d=string.format(
"%ssmallGame/goFood/%s.json",g.resPathConst.SpineRes,c)local e=string.format("%ssmallGame/goFood/%s.atlas",g.resPathConst.
SpineRes,c)a.guide_spine=g.spineSpriteManager:_getSpineSprite(d,e,1)a._touchLayer:addChild(a.guide_spine)a.guide_spine:
playAnimation("shouzhitishi",true)end function startLogic(a)a._touchLayer:regSpTouchHandler(a._roleCpt)end _B(_M,"pauseLogic"
,796,"stopLogic",796)function onFrameHandler(a,b)a:_moveLogic(b)for c,d in ipairs(a.heroRole_list)do d:tick()end a:
checkAddMonster()a:checkRmMonster()for e,f in ipairs(a.monsterRole_list)do if a:checkFadeInScreen(f.data.monsterDto)==1 then
f:tick()end end end function checkRmMonster(a)for b,c in ipairs(a.monsterDto_list)do if a:checkFadeInScreen(c)==2 then local
d=a.monsterSp_list[b]if d then d:dispose()d:removeFromParentAndCleanup(true)end table.remove(a.monsterDto_list,b)table.
remove(a.monsterSp_list,b)table.remove(a.monsterRole_list,b)end end end function checkAddMonster(a)for b,c in ipairs(a.
all_monsterDto_list)do local d=a.all_monsterDto_list[b].monster_id if not a:isHasAddMonster(d)then if a:checkFadeInScreen(c)
==1 then a:createMonster(a.all_monsterDto_list[b])end end end end function isHasAddMonster(a,b)for c,d in ipairs(a.
monsterDto_list)do if d.monster_id==b then return true end end return false end function checkFadeInScreen(a,b)local c=
CCEGLView:sharedOpenGLView():getFrameSize()local d=a._monsterLayer:convertToWorldSpace(b:getRealPos())local e=b:getInitModel(
)local f,g=e[1],e[2]local h=-g/2-100 local i=c.height+g/2+200 local j=d.y<=i local k=d.y>=h local l=d.y<=-g/2-100 local m=0
if j and k then m=1 elseif l then m=2 end return m end function _moveLogic(a,b)a._roleCpt:setPositionY(a._roleCpt:
getPositionY()+b)a._monsterLayer:setPositionY(a._monsterLayer:getPositionY()-b)end _B(_M,"onCameraPosChange",947)function
_updateRolePosY(a,b)a._roleCpt:setPositionY((a._designSize.height/2*2/5)-b)a._touchLayer:setPositionY(-b)end _B(_M,
"resetAudio",128)function dispose(a)if a._roleCpt then a._roleCpt:ReNamedispose()a._roleCpt=nil end if a.monsterSp_list then
for b,c in ipairs(a.monsterSp_list)do if c then c:dispose()c:removeFromParentAndCleanup(true)end end end if a.guide_spine
then a.guide_spine:dispose()end a.monsterRole_list=nil a.monsterDto_list=nil a.monsterSp_list=nil a.heroRole_list=nil a.
heroDto_list=nil a.heroSp_list=nil super.dispose(a)end end)_R("game/modules/smallGame/goFood/layer/PursuerLayer",function(...
)module(...,_SM"smallGame.camera.BaseCameraChildLayer",_PS)BubbleComponent=_RM"smallGame.goFood.components.BubbleComponent"
MOVE_STATE_NORMAL=0 MOVE_STATE_DANGER=1 MOVE_STATE_SAFED=2 function ctor(a,b)super.ctor(a,b)a.options=b a.gate_data=b.
gate_data a.move_state=MOVE_STATE_NORMAL a.pursuer_max_num=5 a.pursuer_cur_num=0 a.pursuer_list={}a:initlayout()a:_addNoter()
end _B(_M,"createInstance",239)function _addNoter(a)regNotification(g.noteConst.GO_FOOD_ADD_PURSUER,a.onAddPursuer,a)end
function _removeNoter(a)if hasNotification(g.noteConst.GO_FOOD_ADD_PURSUER,a)then removeNotification(g.noteConst.
GO_FOOD_ADD_PURSUER,a)end end _B(_M,"_createLayer",237)function initlayout(a)a.component=g.baseJsonUI:new("UI_gofood_pursuer"
)a:initWidgetVariables(a.component)a:addChild(a.component)a._designSize=CCEGLView:sharedOpenGLView():getDesignResolutionSize(
)a.cpt_size=a.component:getContentSize()a.posx=0 a.posy=-a.cpt_size.height a.component:setPosition(ccp(a.posx,a.posy))a:
initLayer()end _B(_M,"initLayer",2)function addPursuers(a)for b=1,a.pursuer_max_num do local c=a:addSpine()local d,e=a[
"Panel_pursuer_"..b]:getPosition()a:moveToTarget(c,ccp(d,e))table.insert(a.pursuer_list,c)end end function addBubble(a)a.
bubble=BubbleComponent:new()a.Panel_bubble3:addChild(a.bubble)if a.bubble then a:playDelayBubble()end end function
playDelayBubble(a)local b=g.databaseManager.smallGameConfigReader:getRowById(1)local c=b.chase_bubble a.bubble:runBubbling(c,
2,false)local d=CCArray:create()local e=CCDelayTime:create(15)d:addObject(e)local f=CCCallFunc:create(function()a:
playDelayBubble()end)d:addObject(f)a.Panel_bubble3:runAction(CCSequence:create(d))end function onAddPursuer(a)if a.
pursuer_cur_num>=a.pursuer_max_num then return end a.pursuer_cur_num=a.pursuer_cur_num+1 local b=a:addSpine()local c,d=a[
"Panel_pursuer_"..a.pursuer_cur_num]:getPosition()a:moveToTarget(b,ccp(c,d))table.insert(a.pursuer_list,b)if a.
pursuer_cur_num==1 then a:addBubble()end end function addSpine(a)local b=g.databaseManager.smallGameConfigReader:
getAllDbData()local c=b[1].spine_pursuer local d=string.format("%ssmallGame/goFood/%s.json",g.resPathConst.SpineRes,c)local e
=string.format("%ssmallGame/goFood/%s.atlas",g.resPathConst.SpineRes,c)local f=g.spineSpriteManager:_getSpineSprite(d,e,1)a.
component:addChild(f)local h=a.component:getContentSize()local i,j=-h.width/2,-a._designSize.height/2-h.height f:setPosition(
ccp(i,-450))f:playAnimation("gofood_xiaobing_run",true)return f end function moveToTarget(a,b,c)b:stopAllActions()local d=
CCArray:create()local e=CCMoveTo:create(1.5,c)d:addObject(e)local f=CCCallFunc:create(function()end)d:addObject(f)b:
runAction(CCSequence:create(d))end function stopPursuersMoveTo(a)for b,c in ipairs(a.pursuer_list)do if c then c:
stopAllActions()end end end function onFrameHandler(a)local b=a.gate_data:getSpeed()if b<=a.gate_data:getDangerSpeed()and a.
move_state~=MOVE_STATE_DANGER then a.move_state=MOVE_STATE_DANGER a:moveToFront()end if b>=a.gate_data:getSafeSpeed()and a.
move_state~=MOVE_STATE_SAFED then a.move_state=MOVE_STATE_SAFED a:moveToBack()end end function onFightFailed(a,b)a:
stopPursuersMoveTo()a.component:stopAllActions()a.Panel_bubble3:stopAllActions()local c=CCArray:create()local d=a.posy+(a.
_designSize.height/2*2/5)local e=CCMoveTo:create(0.6,ccp(a.posx,d))c:addObject(e)local f=CCCallFunc:create(function()a.
component:setVisible(false)if b then b()end end)c:addObject(f)a.component:runAction(CCSequence:create(c))end function
onFightSuccess(a,b)a:stopPursuersMoveTo()a.component:stopAllActions()a.Panel_bubble3:stopAllActions()local c=CCArray:create()
local d=CCMoveTo:create(2/60,ccp(a.posx,a.posy-500))c:addObject(d)local e=CCCallFunc:create(function()if b then b()end end)c:
addObject(e)a.component:runAction(CCSequence:create(c))end function moveToFront(a)a.component:stopAllActions()local b=CCArray
:create()local c=CCMoveTo:create(1,ccp(a.posx,a.posy+150))b:addObject(c)local d=CCCallFunc:create(function()a.component:
setVisible(false)end)b:addObject(d)a.component:runAction(CCSequence:create(b))end function moveToBack(a)a.component:
stopAllActions()local b=CCArray:create()local c=CCMoveTo:create(2/60,ccp(a.posx,a.posy))b:addObject(c)local d=CCCallFunc:
create(function()end)b:addObject(d)a.component:runAction(CCSequence:create(b))end function onCameraPosChange(a,b,c)a:
_updateFrontBg(c)end function _updateFrontBg(a,b)a:setPositionY(b)end function clearPursuersSpineSp(a)for b,c in ipairs(a.
pursuer_list)do if c then c:stopAllActions()c:dispose()end end a.pursuer_list=nil end function dispose(a)a:
clearPursuersSpineSp()if a.bubble then a.bubble:dispose()end if a.component then a.component:stopAllActions()a.component:
removeAllChildrenWithCleanup(true)a.component=nil end a:_removeNoter()super.dispose(a)end end)_R(
"game/modules/smallGame/goFood/layer/RoadLayer",function(...)module(...,_SM"smallGame.goFood.layer.BgLayer",_PS)RoadComponent
=_RM"smallGame.goFood.components.RoadComponent"_B(_M,"ctor",944)function _getGoFoodBG(a)local b=a.gateDto:getRoadTextures()
return b end _B(_M,"_initAudio",2)function _createBgCpt(a,b,c)local d if#b>0 then d=b[1]table.remove(b,1)else local e={
backTextures=a.backTextures}d=RoadComponent:new(e)a._backSp:addChild(d)end return d end function getRoadWidth(a)local b=
RoadComponent:new()return b:getBgSizeW()end _B(_M,"dispose",224)end)_R("game/modules/smallGame/goFood/layer/RoadSideLayer",
function(...)module(...,_SM"smallGame.goFood.layer.BgLayer",_PS)RoadSideComponent=_RM
"smallGame.goFood.components.RoadSideComponent"function ctor(a,b)a.touchWidth=b.touchWidth super.ctor(a,b)end function
_getGoFoodBG(a)local b=a.gateDto:getRoadSideTextures()return b end _B(_M,"_initAudio",2)function _createBgCpt(a,b,c)local d
if#b>0 then d=b[1]table.remove(b,1)else local e={backTextures=a.backTextures,touchWidth=a.touchWidth}d=RoadSideComponent:new(
e)a._backSp:addChild(d)end return d end _B(_M,"dispose",224)end)_R("game/modules/smallGame/goFood/layer/Touch2Layer",function
(...)module(...,_SM"smallGame.camera.BaseCameraChildLayer",_PS)TouchSprite=_RU"touchSprite.TouchSprite"function ctor(a,b)
super.ctor(a,b)a.reg_nodes={}a.limitWidth=b.limitWidth a.moveCb=b.moveCb a.moveSp=b.moveSp a._designSize=CCEGLView:
sharedOpenGLView():getDesignResolutionSize()a:_initLayer()end function _initLayer(a)local b=a._designSize.height/g.config.
design_h local c=a._designSize.width/b a.touchLayer=CCLayerColor:create(ccc4(134,151,127,0),c,a._designSize.height/b)a.
touchLayer:ignoreAnchorPointForPosition(false)a.touchLayer:setAnchorPoint(0.5,0.5)a.touchLayer:setPosition(ccp(0,0))a:
addChild(a.touchLayer)a:setTouchLayer(a.touchLayer)local d=a._designSize.height/g.config.design_h local e=a._designSize.width
/d a.limitLayer=CCLayerColor:create(ccc4(255,151,127,0),a.limitWidth,a._designSize.height/d)a.limitLayer:
ignoreAnchorPointForPosition(false)a.limitLayer:setAnchorPoint(0.5,0.5)a.limitLayer:setPosition(ccp(0,0))a:addChild(a.
limitLayer)end function setTouchLayer(a,b,c)local function d(b,c,d)if b=="began"then a:onTouch(1,c,d)return true elseif b==
"moved"then a:onTouch(2,c,d)elseif b=="ended"then a:onTouch(3,c,d)elseif b=="cancelled"then a:onTouch(4,c,d)end end b:
setTouchEnabled(true)b:registerScriptTouchHandler(d,false,-128,false)end function regSpTouchHandler(a,b)a.cur_sp=b end
function unRegSpTouchHandler(a,b)a.cur_sp=nil end _B(_M,"isRegTouch",3511)function onTouch(a,b,c,d)if b==1 then a:touchBegan(
c,d)elseif b==2 then a:touchMove(c,d)elseif b==3 then a:touchEnded(c,d)elseif b==4 then a:touchCancel(c,d)end end function
touchBegan(a,b,c)if a.cur_sp then local d,e=a.cur_sp:getPosition()local f=a.cur_sp:getParent():convertToNodeSpace(ccp(b,c))a.
diff_x=f.x-d end end function touchMove(a,b,c)if not a.diff_x or not a.cur_sp then return end if a.moveCb then a.moveCb()end
local d=a.limitWidth local e=a.cur_sp:getRoleSize().width local f,g=a.cur_sp:getPosition()local h=a.cur_sp:getParent():
convertToNodeSpace(ccp(b,c))local i=h.x-a.diff_x if i<e/2 then i=e/2 elseif i>d-e/2 then i=d-e/2 end a.cur_sp:setPosition(
ccp(i,g))end _B(_M,"touchEnded",519,"touchCancel",519,"onCameraPosChange",947)function _updateRolePosY(a,b)a.touchLayer:
setPositionY(b)end _B(_M,"resetAudio",128,"dispose",3069)end)_R("game/modules/smallGame/goFood/layer/TouchLayer",function(...
)module(...,_SM"smallGame.camera.BaseCameraChildLayer",_PS)TouchSprite=_RU"touchSprite.TouchSprite"function ctor(a,b)super.
ctor(a,b)a.reg_nodes={}a.limitWidth=b.limitWidth a._designSize=CCEGLView:sharedOpenGLView():getDesignResolutionSize()a:
_initLayer()end function _initLayer(a)local b=a._designSize.height/g.config.design_h a.touchLayer=CCLayerColor:create(ccc4(
134,151,127,0),a.limitWidth,a._designSize.height/b)a.touchLayer:ignoreAnchorPointForPosition(false)a.touchLayer:
setAnchorPoint(0.5,0.5)a.touchLayer:setPosition(ccp(0,0))a:addChild(a.touchLayer)SpriteTouchEvent.setTouchLayer(a.touchLayer)
end function regSpTouchHandler(a,b)local c=a:isRegTouch(b)if not c then local d=TouchSprite:new({creater=function()return b
end})d:registerTouchEvent(function(b,c,d,e)if a:isRegTouch(e)then a:onTouch(b,c,d,e)end end)table.insert(a.reg_nodes,b)end
end function unRegSpTouchHandler(a,b)for c=#a.reg_nodes,1,-1 do if a.reg_nodes[c]==b then table.remove(a.reg_nodes,c)end end
end _B(_M,"isRegTouch",3511)function onTouch(a,b,c,d,e)if b==1 then a:touchBegan(c,d,e)elseif b==2 then a:touchMove(c,d,e)
elseif b==3 then a:touchEnded(c,d,e)elseif b==4 then a:touchCancel(c,d,e)end end function touchBegan(a,b,c,d)local e,f=d:
getPosition()local g=d:getParent():convertToNodeSpace(ccp(b,c))if d then a.diff_x=g.x-e end end function touchMove(a,b,c,d)if
not a.diff_x then return end local e=a.touchLayer:getContentSize().width local f=d:getRoleSize().width local g,h=d:
getPosition()local i=d:getParent():convertToNodeSpace(ccp(b,c))local j=i.x-a.diff_x if j<f/2 then j=f/2 elseif j>e-f/2 then j
=e-f/2 end d:setPosition(ccp(j,h))end _B(_M,"touchEnded",519,"touchCancel",519,"onCameraPosChange",947)function
_updateRolePosY(a,b)a.touchLayer:setPositionY(b)end _B(_M,"resetAudio",128,"dispose",3069)end)_R(
"game/modules/smallGame/goFood/logic/objects/AddSpeedMonsteRole",function(...)module(...,_SM
"smallGame.goFood.logic.objects.BaseRole",_PS)MonsterParamData=_RM"smallGame.goFood.goFoodBT.data.MonsterParamData"
AddSpeedMonsterBT=_RM"smallGame.goFood.goFoodBT.AddSpeedMonsterBT"function _createParamData(a,b)return MonsterParamData:new(b
)end function _createTree(a)return AddSpeedMonsterBT:new()end _B(_M,"tick",525,"dispose",119)end)_R(
"game/modules/smallGame/goFood/logic/objects/BaseRole",function(...)module(...,seeall("lib.Class"),_PS)function setData(a,b,c
)a.sprite=c a.data=b a:_initParamData(b)a:_initTree()end function _initParamData(a,b)a._paramData=a:_createParamData(b)end
_B(_M,"_createParamData",36)function _initTree(a)a._tree=a:_createTree()a._tree:initTree(a._paramData)end _B(_M,"_createTree"
,7)function tick(a)a._tree:render()a.die=a._paramData.die end _B(_M,"pause",2,"resume",2)function getPosition(a)return a.
sprite:getPosition()end _B(_M,"roleOut",36,"dispose",119)end)_R("game/modules/smallGame/goFood/logic/objects/HeroRole",
function(...)module(...,_SM"smallGame.goFood.logic.objects.BaseRole",_PS)HeroParamData=_RM
"smallGame.goFood.goFoodBT.data.HeroParamData"GoFoodHeroBT=_RM"smallGame.goFood.goFoodBT.GoFoodHeroBT"function
_createParamData(a,b)return HeroParamData:new(b)end function _createTree(a)return GoFoodHeroBT:new()end _B(_M,"tick",525,
"dispose",119)end)_R("game/modules/smallGame/goFood/logic/objects/ReduceSpeedMonsterRole",function(...)module(...,_SM
"smallGame.goFood.logic.objects.BaseRole",_PS)ReduceSpeedMonsterParamData=_RM
"smallGame.goFood.goFoodBT.data.ReduceSpeedMonsterParamData"ReduceSpeedMonsterBT=_RM
"smallGame.goFood.goFoodBT.ReduceSpeedMonsterBT"function _createParamData(a,b)return ReduceSpeedMonsterParamData:new(b)end
function _createTree(a)return ReduceSpeedMonsterBT:new()end _B(_M,"tick",525,"dispose",119)end)_R(
"game/modules/smallGame/goFood/manager/MonsterCptFactory",function(...)module(...,seeall("lib.Class"),_PS)MonsterDto=_RM
"smallGame.goFood.dto.MonsterDto"MonsterComponent=_RM"smallGame.goFood.components.MonsterComponent"
ReduceSpeedMonsterComponent=_RM"smallGame.goFood.components.ReduceSpeedMonsterComponent"MONSTER_1=1 MONSTER_2=2 _B(_M,"ins",
951)function ctor(a,b)a.args=b end _B(_M,"createMonster",3109)function createMonster1(a)local b=a.args.monsterDto local c=a:
createComponent(b)return c end function createMonster2(a)local b=a.args.monsterDto local c=a.args.parent local d=a:
createReduceSpeedComponent(b,c)return d end function createComponent(a,b)local c=MonsterComponent:new({monsterDto=b})return c
end function createReduceSpeedComponent(a,b)local c=ReduceSpeedMonsterComponent:new({monsterDto=b})return c end end)_R(
"game/modules/smallGame/goFood/manager/MonsterDtoFactory",function(...)module(...,seeall("lib.Class"),_PS)MonsterDto=_RM
"smallGame.goFood.dto.MonsterDto"MONSTER_1=1 MONSTER_2=2 _B(_M,"ins",951)function ctor(a,b)a.args=b end _B(_M,"createMonster"
,3109,"createMonster1",3599,"createMonster2",3599)function createMonsterDto(a,b,c)local d=g.databaseManager.
goFoodMonsterReader:getRowById(b)local e=(c-1)*640+d.coordinate[2]local f=d.coordinate[1]local h={}h.map_num=c h.monster_Db=d
h.real_pos=ccp(f,e)local i=MonsterDto:new()i:initData(h)return i end end)_R(
"game/modules/smallGame/goFood/manager/MonsterRoleFactory",function(...)module(...,seeall("lib.Class"),_PS)AddSpeedMonsteRole
=_RM"smallGame.goFood.logic.objects.AddSpeedMonsteRole"ReduceSpeedMonsterRole=_RM
"smallGame.goFood.logic.objects.ReduceSpeedMonsterRole"MONSTER_1=1 MONSTER_2=2 _B(_M,"ins",951)function ctor(a,b)a.args=b end
_B(_M,"createMonster",3109)function createMonster1(a)local b=a.args.paramData local c=a.args.monsterCpt local d=a:createRole(
b,c)return d end function createMonster2(a)local b=a.args.paramData local c=a.args.monsterCpt local d=a:
createReduceSpeedRole(b,c)return d end function createRole(a,b,c)local d=AddSpeedMonsteRole:new()d:setData(b,c)return d end
function createReduceSpeedRole(a,b,c)local d=ReduceSpeedMonsterRole:new()d:setData(b,c)return d end end)_R(
"game/modules/smallGame/goFood/panel/GoFoodFightMainLayer",function(...)module(...,_SU"BaseUI",_PS)CameraLayer=_RM
"smallGame.camera.CameraLayer"BgLayer=_RM"smallGame.goFood.layer.BgLayer"RoadLayer=_RM"smallGame.goFood.layer.RoadLayer"
FrontLayer=_RM"smallGame.goFood.layer.FrontLayer"MonsterLayer=_RM"smallGame.goFood.layer.Monster2Layer"PursuerLayer=_RM
"smallGame.goFood.layer.PursuerLayer"TouchLayer=_RM"smallGame.goFood.layer.TouchLayer"RoadSideLayer=_RM
"smallGame.goFood.layer.RoadSideLayer"ScoreComponent=_RM"smallGame.goFood.components.ScoreComponent"function ctor(a,b)super.
ctor(a)a._shakeContainer=b.root a.gate_data=b.gate_data a.isPause=false a:_initLayout()a:_addNoter()end function _addNoter(a)
if a._addedNoter then return end a._addedNoter=true end function _removeNoter(a)if not a._addedNoter then return end a.
_addedNoter=false end function _initLayout(a)a._cameraContainer=CameraLayer:new()a:addChild(a._cameraContainer)local b={}b.
cameraContainer=a._cameraContainer b.gateDto=a.gate_data a.bgLayer=BgLayer:new(b)a._cameraContainer:addToCamera(a.bgLayer)a.
roadLayer=RoadLayer:new({gateDto=a.gate_data})a._cameraContainer:addToCamera(a.roadLayer)a.monsterLayer=MonsterLayer:new({
gate_data=a.gate_data,touchWidth=a.roadLayer:getRoadWidth()})a._cameraContainer:addToCamera(a.monsterLayer)a.roadSideLayer=
RoadSideLayer:new({gateDto=a.gate_data,touchWidth=a.roadLayer:getRoadWidth()})a._cameraContainer:addToCamera(a.roadSideLayer)
a._frontBgLayer=FrontLayer:new()a._cameraContainer:addToCamera(a._frontBgLayer)end function startRun(a)a.isPause=false if a.
monsterLayer then a.monsterLayer:startLogic()end a._tickerID=a._tickerID or g.timerManager:addFrameFunc(function()a:
_onFrameHandler()end)end function pauseRun(a)a.isPause=true if a.monsterLayer then a.monsterLayer:pauseLogic()end end
function stopRun(a)if a._tickerID then g.timerManager:removeFrameFunc(a._tickerID)a._tickerID=nil end if a.monsterLayer then
a.monsterLayer:stopLogic()end end function _onFrameHandler(a)if a.isPause then return end local b=a.gate_data:getSpeed()if a.
gate_data:checkFailed()then sendNotification(g.noteConst.GO_FOOD_FIGHT_FAILED)return end a.bgLayer:setBackSpSpeed(b)a.bgLayer
:startMoveBg()a.roadLayer:setBackSpSpeed(b)a.roadLayer:startMoveBg()a.roadSideLayer:setBackSpSpeed(b)a.roadSideLayer:
startMoveBg()a.monsterLayer:onFrameHandler(b)end _B(_M,"_createLayer",237)function dispose(a)a:_removeNoter()if a._tickerID
then g.timerManager:removeFrameFunc(a._tickerID)a._tickerID=nil end if a.bgLayer then a.bgLayer:dispose()a.bgLayer=nil end if
a.roadLayer then a.roadLayer:dispose()a.roadLayer=nil end if a.monsterLayer then a.monsterLayer:dispose()a.monsterLayer=nil
end if a.roadSideLayer then a.roadSideLayer:dispose()a.roadSideLayer=nil end if a._frontBgLayer then a._frontBgLayer:dispose(
)a._frontBgLayer=nil end if a._cameraContainer then a._cameraContainer:stopAllActions()a._cameraContainer:dispose()a.
_cameraContainer=nil end if a.gate_data then a.gate_data:reset()a.gate_data=nil end super.dispose(a)end end)_R(
"game/modules/smallGame/goFood/panel/GoFoodFightPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=_RU
"UIEffectUtil"EnterViewProxy=_RM"smallGame.enterView.EnterViewProxy"CountDownComponent=_RM
"smallGame.goFood.components.CountDownComponent"TimeLineComponent=_RM"smallGame.goFood.components.TimeLineComponent"
ScoreComponent=_RM"smallGame.goFood.components.ScoreComponent"GoFoodFightMainLayer=_RM
"smallGame.goFood.panel.GoFoodFightMainLayer"GoFoodFightPauseLayer=_RM"smallGame.goFood.panel.GoFoodFightPauseLayer"function
getName(a)return g.panelNameConst.goFoodFightPanel end function addNoter(a)regNotification(g.noteConst.GO_FOOD_SET_SCORE,a.
updateScoreCpt,a)regNotification(g.noteConst.GO_FOOD_FIGHT_FAILED,a.onFightFailed,a)regNotification(g.noteConst.
ENTER_VIEW_CLOSE_FIGHTPANEL,a.close,a)regNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME,a.close,a)end function
removeNoter(a)if hasNotification(g.noteConst.GO_FOOD_SET_SCORE,a)then removeNotification(g.noteConst.GO_FOOD_SET_SCORE,a)end
if hasNotification(g.noteConst.GO_FOOD_FIGHT_FAILED,a)then removeNotification(g.noteConst.GO_FOOD_FIGHT_FAILED,a)end if
hasNotification(g.noteConst.ENTER_VIEW_CLOSE_FIGHTPANEL,a)then removeNotification(g.noteConst.ENTER_VIEW_CLOSE_FIGHTPANEL,a)
end if hasNotification(g.noteConst.ENTER_VIEW_CLOSE_SMALLGAME,a)then removeNotification(g.noteConst.
ENTER_VIEW_CLOSE_SMALLGAME,a)end end function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=EnterViewProxy:ins()a.gate_data=c.gate_data
a.countDown=nil a.timeLine=nil a.scoreCpt=nil a.isCountDown=true a.bgList={}a:dataReady()end _B(_M,"dataReady",2357,"loadRes"
,2,"removeRes",2)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_gofood_main")a:initWidgetVariables(a.panel)a:addWidget(a
.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initPanel()end function
createTabEvent(a)local b={}b["Button_back"]=function()if a.isCountDown then return end a:clickBackHandler()end return b end
_B(_M,"createTabSound",1920)function initPanel(a)a:initBackBtnSt()a:createMainLayer()a:createCountDown()a:createTimeLine()a:
createSourceCpt()a:startFight()end function initBackBtnSt(a)a.Button_back:setVisible(not a.proxy:checkGuideGate(a.gate_data.
gate_id))end function createMainLayer(a)local b={}b.root=a.panel b.gate_data=a.gate_data a._mainLayer=GoFoodFightMainLayer:
new(b)a.Panel_main:addNode(a._mainLayer)end function createCountDown(a)local b=function()a:countDownHandler()end local c={}c.
endCb=b a.countDown=CountDownComponent:new(c)a.countDown:setPosition(ccp(-a.countDown:getContentSize().width/2,-a.countDown:
getContentSize().height/2))a.Panel_daojishi:addChild(a.countDown)end function countDownHandler(a)a.isCountDown=false a.
timeLine:startTimeLine()a._mainLayer:startRun()end function createTimeLine(a)local b=function()a:onFightSuccess()end local c=
{}c.gate_data=a.gate_data c.time=a.gate_data:getGateTime()c.endCb=b a.timeLine=TimeLineComponent:new(c)a.Panel_time:addChild(
a.timeLine)end function onFightSuccess(a)a._mainLayer:stopRun()a.proxy:sendFinishPass(a.gate_data,a.gate_data.gate_id,1,{
branch_data=a.gate_data})end function onFightFailed(a)a.timeLine:stopTimeLine()a._mainLayer:stopRun()a.proxy:sendFinishPass(a
.gate_data,a.gate_data.gate_id,2,{branch_data=a.gate_data})end function createSourceCpt(a)a.scoreCpt=ScoreComponent:new()a.
Panel_score:addChild(a.scoreCpt)end function updateScoreCpt(a)a.scoreCpt:setScore(a.gate_data:getScore())end function
startFight(a)a.countDown:startTimer()end _B(_M,"pauseFight",2,"recFight",2)function clickBackHandler(a)a:onPauseHandler()end
function onPauseHandler(a)if a.pauseView then return end local b=function()local b=function()end a.proxy:sendLeavePass(a.
gate_data.gate_id,1,b)a:close()end local c=function()a:recFight()if a.pauseView then a.pauseView:dispose()a.pauseView:
removeFromParentAndCleanup(true)a.pauseView=nil end end a.pauseView=GoFoodFightPauseLayer:new(nil,c,b)a:addChild(a.pauseView)
end function _removeTicker(a)a.panel:stopAllActions()end function _createLayer(a)return display.newNode()end function
dispose(a)a:_removeTicker()if a._mainLayer then a._mainLayer:dispose()a._mainLayer:removeFromParentAndCleanup(true)a.
_mainLayer=nil end if a.scoreCpt then a.scoreCpt:dispose()a.scoreCpt:removeFromParentAndCleanup(true)a.scoreCpt=nil end if a.
countDown then a.countDown:dispose()a.countDown:removeFromParentAndCleanup(true)a.countDown=nil end if a.timeLine then a.
timeLine:dispose()a.timeLine:removeFromParentAndCleanup(true)a.timeLine=nil end a:removeNoter()a:removeRes()super.dispose(a)
end end)_R("game/modules/smallGame/goFood/panel/GoFoodFightPauseLayer",function()return function(...)module(...,seeall(
"lib.Class"),_PS)_B(_M,"createInstance",198)local win_w=g.config.fixSize.width local win_h=g.config.fixSize.height if(not
IS_SERVER)then local size=CCEGLView:sharedOpenGLView():getDesignResolutionSize()win_w=size.width win_h=size.height end local
imagePath="gameImage/fightImage/"function ctor(a,b,c,d)local e=CCDirector:sharedDirector():getRunningScene():getContentSize()
a:setContentSize(e)a:loadSpriteFrames()if b then a:addChild(b)b:setPosition(ccp(win_w/2,win_h/2))end local f=imagePath..
"back.png"local g=imagePath.."exit.png"local h=CCSprite:create(f)local i=CCSprite:create(f)i:setColor(ccc3(125,125,125))local
j=CCSprite:create(g)local k=CCSprite:create(g)k:setColor(ccc3(125,125,125))local l=CCMenuItemSprite:create(h,i);l:
registerScriptTapHandler(function()AudioEngine.playEffectByID(2)if c then c()end end)local m=CCMenuItemSprite:create(j,k);m:
registerScriptTapHandler(function()AudioEngine.stopAllEffects()AudioEngine.playEffectByID(2)if d then d()end end)local n=
CCArray:create()n:addObject(m)n:addObject(l)local o=CCMenu:createWithArray(n)a:addChild(o)o:
alignItemsHorizontallyWithPadding(60)o:setPosition(ccp(win_w/2,win_h/2))end function loadSpriteFrames(a)CCTextureCache:
sharedTextureCache():removeUnusedTextures()local function b(a)local b=table.concat({"gameImage/fightImage/",a})if(
CCTextureCache:sharedTextureCache():textureForKey(table.concat({b,".pvr.ccz"})))then return end CCSpriteFrameCache:
sharedSpriteFrameCache():addSpriteFramesWithFile(table.concat({b,".plist"}))end b("fightDefPic")end end end,true)_R("game/modules/smallGame/enterView/panel/EnterViewRewardPanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"or not c.gate_data then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.gate_data=c.gate_data end function getName(a)return g.panelNameConst.enterViewRewardPanel end end)
