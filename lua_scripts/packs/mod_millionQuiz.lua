local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/millionQuiz/MillionQuizAnswerPanel",function(...) module(...,_SU"BasePanel",_PS)
millionQuizData=g.mainData.millionQuizData
millionQuizProxy=_RM("millionQuiz.MillionQuizProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=UIEffectUtil.FrameRate
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a,b)
a.choose=nil
a:initPanel()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_millionQuiz_answer")
a:addWidget(a.panel)
a:loadRes()
a:initComp()
a:onGetMsg()
a:regNote()
a:resetUI()
a:setDataToUI()
end
function initComp(a)
a.answerComp={}
a.answerPnl=a.panel:getUIByName("Panel_answer")
a.restPnl=a.panel:getUIByName("Panel_rest")
a.questionLab=a.panel:getUIByName("Label_question")
a.ansTime=a.panel:getUIByName("Label_answerTime")
a.infoLab=a.panel:getUIByName("Label_remainInfo")
a.progressLab=a.panel:getUIByName("Label_progress")
a.confirmBtn=a.panel:getUIByName("Button_confirm")
a.resultLab=a.panel:getUIByName("Label_result")
a.restTime=a.panel:getUIByName("Label_restTime")
a.restTimer=LessTimeLabelAdapter:new()
a.restTimer:regInfo(a.restTime,millionQuizData.createTimeStr,millionQuizData)
a.ansTimer=LessTimeLabelAdapter:new()
a.ansTimer:regInfo(a.ansTime,millionQuizData.createTimeStr,millionQuizData)
for b=1,3 do
local c={}
c.text=a.panel:getUIByName("Label_answer"..b)
c.chooseImg=a.panel:getUIByName("Image_choose_answer"..b)
c.touch=a.panel:getUIByName("Panel_answer"..b)
local function d(c,d)
if d==TOUCH_EVENT_BEGAN then
elseif d==TOUCH_EVENT_ENDED then
a:touchAnswer(b)
end
end
c.touch:addTouchEventListener(d)
a.answerComp[b]=c
end
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function touchAnswer(a,b)
if a.choose then
a.answerComp[a.choose].chooseImg:setVisible(false)
end
a.answerComp[b].chooseImg:setVisible(true)
a.choose=b
AudioEngine.playEffectByID(65)
end
function setDataToUI(a)
local b=g.timeManager:getServerTime()
local c=millionQuizData
local d=c:getSData()
local e=c.curQuestion
if not e then
Logger.showFatal("后端未传question")
end
a.questionLab:setText(e[1])
for f=1,3 do
a.answerComp[f].text:setText(e[f+1])
end
a.progressLab:setText(string.format("%d/%d",c.progress,c.len))
local h=g.timeManager:getServerTime()
local i=c.stateTb[c.phase-1]+c.progress*(d.time+d.interval)
if c.state=="answer"then
if c.userAnswer then
a:touchAnswer(c.userAnswer)
a.confirmBtn:setTouchEnabled(false)
for j=1,3 do
a.answerComp[j].touch:setTouchEnabled(false)
end
g.util:shader(a.confirmBtn,1,true)
else
a.confirmBtn:setTouchEnabled(true)
g.util:shader(a.confirmBtn,0,true)
end
a.restPnl:setVisible(false)
a.ansTimer:setLessTime(i-d.interval-h)
elseif c.state=="rest"or c.state=="extendRest"then
if c.userAnswer then
a:touchAnswer(c.userAnswer)
end
a.restPnl:setVisible(true)
if c.userAnswer and c.curAnswer==c.userAnswer then
a.resultLab:setVisible(true)
else
a.resultLab:setVisible(false)
end
if c.progress==d.number then
a.restTimer:setLessTime(i+d.last_rest_plus-h)
else
a.restTimer:setLessTime(i-h)
end
end
end
function resetUI(a)
for b=1,3 do
a.answerComp[b].chooseImg:setVisible(false)
a.answerComp[b].touch:setTouchEnabled(true)
end
a.choose=nil
end
_B(_M,"loadRes",2,"removeRes",2)
function regNote(a)
regNotification(g.noteConst.MILLIONQUIZ_GET_PEOPLE_NUM_MSG,a.onGetMsg,a)
regNotification(g.noteConst.MILLIONQUIZ_STATE_CHG,a.onStateChg,a)
end
function removeNote(a)
removeNotification(g.noteConst.MILLIONQUIZ_GET_PEOPLE_NUM_MSG,a)
removeNotification(g.noteConst.MILLIONQUIZ_STATE_CHG,a)
end
function onStateChg(a)
local b=true
local c=millionQuizData
if c.state=="rest"then
a.infoLab:setVisible(false)
if c.answers==c.progress then
g.alertSuspend:showAlert(lang("ui_2567"))
AudioEngine.playEffectByID(400)
else
if c.revive_num>=c.reviveMax then
a:close()
b=false
else
g.moduleManager.open(g.panelNameConst.millionQuizRevivePanel)
end
if c.userAnswer then
g.alertSuspend:showAlert(lang("translate_1508"))
end
AudioEngine.playEffectByID(538)
end
elseif c.state=="answer"then
if c.answers<c.progress-1 then
g.moduleManager.close(g.panelNameConst.millionQuizRevivePanel)
a:close()
b=false
if c.answers>0 then
g.moduleManager.open(g.panelNameConst.millionQuizCompletePanel)
end
else
a:resetUI()
end
elseif c.state=="extendRest"then
b=false
if c.answers<c.progress then
g.moduleManager.close(g.panelNameConst.millionQuizRevivePanel)
a:close()
g.moduleManager.open(g.panelNameConst.millionQuizCompletePanel)
end
elseif c.state=="end"then
if c.answers==c.len then
a:close()
b=false
if c.finalPeople then
g.moduleManager.open(g.panelNameConst.millionQuizCompletePanel)
else
g.alertSuspend:showAlert(lang("translate_1509"))
end
end
end
if b then
a:setDataToUI()
end
end
function onGetMsg(a)
local b=millionQuizData.msg.num
if b then
a.infoLab:setText(millionQuizData.msg.num)
a.infoLab:setVisible(true)
else
a.infoLab:setVisible(false)
end
end
function createTabSound(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_barrage"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createTabEvent(a)
local b={}
b["Button_confirm"]=
function()
if a.choose then
local b=function()
a.confirmBtn:setTouchEnabled(false)
g.util:shader(a.confirmBtn,1,true)
for b=1,3 do
a.answerComp[b].touch:setTouchEnabled(false)
end
end
millionQuizData:sendAnswer(a.choose,b)
else
g.alertSuspend:showAlert(lang("translate_1510"))
end
end
b["Button_back"]=
function()
a:close()
end
b["Button_barrage"]=
function()
g.moduleManager.open(g.panelNameConst.barragePanel,{roomId=60})
end
return b
end
function getName(a)return g.panelNameConst.millionQuizAnswerPanel end
function clear(a)
a.restTimer:dispose()
a.ansTimer:dispose()
a:removeNote()
a:removeRes()
super.clear(a)
end end)
_R("game/modules/millionQuiz/MillionQuizCompletePanel",function(...) module(...,_SU"BasePanel",_PS)
millionQuizData=g.mainData.millionQuizData
millionQuizProxy=_RM("millionQuiz.MillionQuizProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=UIEffectUtil.FrameRate
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_millionQuiz_result")
a:addWidget(a.panel)
a:loadRes()
a:initComp()
a:regNote()
a:setDataToUI()
end
function initComp(a)
a.resultPnl=a.panel:getUIByName("Panel_resultInfo")
a.rewardLV=a.panel:getUIByName("ListView_reward")
a.spinePnl=a.panel:getUIByName("Panel_spine")
a.confirmBtn=a.panel:getUIByName("Button_ok")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_title"),"000000",1)
a.bigSpine=g.spineSpriteManager:getLihuiSprite(1293)
a.spinePnl:addChild(a.bigSpine)
a.btnArm=UIEffectUtil:playArmature("datijiesuanTX_ui",nil,ccp(0,0),0,a.confirmBtn)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
AudioEngine.playEffectByID(427)
local b=millionQuizData.answers
local c={["type"]=2,["fontSize"]=24,["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
if b==millionQuizData.len then
AudioEngine.playEffectByID(473)
a.changjingArm=UIEffectUtil:playArmature("datijiesuanTX_changjing",nil,ccp(568,320),0,a.panel)
local d=string.format(lang("translate_1514"),b,millionQuizData.finalPeople)
local e,f=g.richTextUtil:hypertextToTable(d)
a.infoLab=g.richTextUtil:createRichTextFromTable(e,nil,c)
else
local h=string.format(lang("translate_1515"),b)
local i,j=g.richTextUtil:hypertextToTable(h)
a.infoLab=g.richTextUtil:createRichTextFromTable(i,nil,c)
end
a.resultPnl:addChild(a.infoLab)
local k
if b==millionQuizData.len then
local l=millionQuizData.finalPeople
local m=clone(g.databaseManager.millionQuizRewardReader:getRowById(b+1).reward,true)
for n,o in ipairs(m)do
o[3]=math.floor(o[3]/l)
end
k={}
for p,q in ipairs(g.databaseManager.millionQuizRewardReader:getRowById(b).reward)do
table.insert(k,q)
end
for r,s in ipairs(m)do
table.insert(k,s)
end
else
k=g.databaseManager.millionQuizRewardReader:getRowById(b).reward
end
for t,u in ipairs(k)do
rewardIcon=g.priceIconFactory:createIconByTable(u,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local v=g.priceIconFactory:getNameByTable(u)
local w=g.priceIconFactory:getPriceQualityByTypeAndID(u[1],u[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
a.rewards=k
local x=function(...)
g.alertSuspend:showAlert(lang("translate_1516"))
a:close()
end
a.closeTimer=g.timerManager:addTimer(60,nil,x,1,nil,nil,0)
end
function loadRes(a)
g.assetManager:loadRes("common/datijiesuanTX_changjing")
g.assetManager:loadRes("common/datijiesuanTX_ui")
end
function removeRes(a)
g.assetManager:removeRes("common/datijiesuanTX_changjing")
g.assetManager:removeRes("common/datijiesuanTX_ui")
end
_B(_M,"regNote",2,"removeNote",2)
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_ok"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createTabEvent(a)
local b={}
b["Button_back"]=
function()
a:close()
end
b["Button_ok"]=
function()
if a.closeTimer then
g.timerManager:removeTimer(a.closeTimer)
a.closeTimer=nil
end
millionQuizData:sendGetReward(a.rewards)
end
return b
end
function getName(a)return g.panelNameConst.millionQuizCompletePanel end
function clear(a)
a.bigSpine:dispose()
if a.closeTimer then
g.timerManager:removeTimer(a.closeTimer)
a.closeTimer=nil
end
a:removeNote()
a:removeRes()
super.clear(a)
end end)
_R("game/modules/millionQuiz/MillionQuizPanel",function(...) module(...,_SU"BasePanel",_PS)
millionQuizData=g.mainData.millionQuizData
millionQuizProxy=_RM("millionQuiz.MillionQuizProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=UIEffectUtil.FrameRate
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
LessTimeLabelAdapter2=_RU"LessTimeLabelAdapter2"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_millionQuiz_mine")
a:addWidget(a.panel)
a:loadRes()
a:initComp()
a:regNote()
a:setDataToUI()
AudioEngine.stopAllEffects()
end
function initComp(a)
a.actTime={}
a.redBagImg=a.panel:getUIByName("Image_redPacket")
a.redBagTimeLab=a.panel:getUIByName("Label_redBagTime")
a.lotsGoldPnl=a.panel:getUIByName("Panel_lotsGold")
a.actTime.bg=a.panel:getUIByName("Panel_activityTime")
a.actTime.hour=a.panel:getUIByName("Label_activityTime_h")
a.actTime.minute=a.panel:getUIByName("Label_activityTime_m")
a.actTime.second=a.panel:getUIByName("Label_activityTime_s")
a.spinePnl=a.panel:getUIByName("Panel_spine")
a.beginBtn=a.panel:getUIByName("Button_begin")
a.infoPnl=a.panel:getUIByName("Panel_info")
a.barrageBtn=a.panel:getUIByName("Button_barrage")
a.barrageBtn:setTouchEnabled(false)
g.uiEffectUtil:playArmature("datikaishiTX_changjing",nil,ccp(568,320),0,a.panel)
a.redBagTimer=LessTimeLabelAdapter:new()
a.redBagTimer:regInfo(a.redBagTimeLab,millionQuizData.createTimeStr,millionQuizData,a.redBagTimerComplete,a)
a.actTime.actTimer=LessTimeLabelAdapter2:new()
a.actTime.actTimer:regInfo(a.actTime.hour,a.actTimerFunc,a,a.actTimerComplete,a)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_red"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_tips"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_red2"),"000000",1)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function redBagTimerComplete(a)a.redBagImg:setVisible(false)end
function actTimerFunc(a,b)
local c=g.timeUtil:getTimeTbBySecond(b)
a.actTime.hour:setText(c[1])
a.actTime.minute:setText(c[2])
a.actTime.second:setText(c[3])
end
function actTimerComplete(a)a.actTime.bg:setVisible(false)end
function setDataToUI(a)
local b=function()
if not tolua.isnull(a.barrageBtn)then
a.barrageBtn:setTouchEnabled(true)
end
end
BarrageProxy:enterRoom(60,b,true)
a:initUI()
a:refreshData()
end
function loadRes(a)g.assetManager:loadRes("common/datikaishiTX_changjing")end
function removeRes(a)g.assetManager:removeRes("common/datikaishiTX_changjing")end
function regNote(a)
regNotification(g.noteConst.MILLIONQUIZ_STATE_CHG,a.onStateChg,a)
regNotification(g.noteConst.MILLIONQUIZ_REDBAG_NOTICE,a.onGetRedBagNotice,a)
end
function removeNote(a)
removeNotification(g.noteConst.MILLIONQUIZ_STATE_CHG,a)
removeNotification(g.noteConst.MILLIONQUIZ_REDBAG_NOTICE,a)
end
function onGetMsg(a)
local b=millionQuizData.lastNum
if a.infoLab then
a.infoLab:removeFromParentAndCleanup(true)
a.infoLab=nil
end
if b then
local c={["type"]=2,["fontSize"]=24,["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local d=string.format(lang("translate_1511"),b)
local e,f=g.richTextUtil:hypertextToTable(d)
a.infoLab=g.richTextUtil:createRichTextFromTable(e,nil,c)
a.infoPnl:addChild(a.infoLab)
end
end
function initUI(a)
local b=g.timeManager:getServerTime()
a.actTime.bg:setVisible(false)
a.redBagImg:setVisible(false)
a.bigSpine=g.spineSpriteManager:getLihuiSprite(1293)
a.spinePnl:addChild(a.bigSpine)
a:onGetMsg()
end
function onStateChg(a)
if millionQuizData.state=="answer"and millionQuizData.progress==1 then
g.moduleManager.open(g.panelNameConst.millionQuizAnswerPanel)
end
a:refreshData()
end
function refreshData(a)
local b=g.timeManager:getServerTime()
if millionQuizData.state=="end"then
a.redBagImg:setVisible(true)
a.redBagTimer:setLessTime(millionQuizData.stateTb[millionQuizData.phase]-b)
elseif millionQuizData.state=="pre"then
a:onGetMsg()
a.actTime.bg:setVisible(true)
a.actTime.actTimer:setLessTime(millionQuizData.stateTb[millionQuizData.phase]-b)
elseif millionQuizData.state=="over"then
a:onGetMsg()
a.actTime.bg:setVisible(false)
end
end
function onGetRedBagNotice(a)
a.redBagImg:setVisible(false)
g.moduleManager.open(g.panelNameConst.millionQuizRedBagPanel)
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_begin"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_illustration"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardPre"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_barrage"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createTabEvent(a)
local b={}
b["Button_back"]=
function()
a:close()
end
b["Button_begin"]=
function()
if millionQuizData.state=="answer"or millionQuizData.state=="rest"then
if millionQuizData.answers<millionQuizData.progress-1 then
g.alertSuspend:showAlert(lang("translate_1512"))
elseif millionQuizData.state=="rest"and millionQuizData.answers<millionQuizData.progress then
g.alertSuspend:showAlert(lang("translate_1512"))
else
g.moduleManager.open(g.panelNameConst.millionQuizAnswerPanel)
end
else
g.alertSuspend:showAlert(lang("translate_1513"))
end
end
b["Button_illustration"]=
function()
g.moduleManager.open(g.panelNameConst.introductionPanel,42)
end
b["Button_rewardPre"]=
function()
g.moduleManager.open(g.panelNameConst.millionQuizRewardPrePanel)
end
b["Button_barrage"]=
function()
g.moduleManager.open(g.panelNameConst.barragePanel,{roomId=60})
end
return b
end
function getName(a)return g.panelNameConst.millionQuizPanel end
function clear(a)
a.bigSpine:dispose()
BarrageProxy:leaveRoom()
a.redBagTimer:dispose()
a.actTime.actTimer:dispose()
a:removeNote()
a:removeRes()
millionQuizData:sendLeave()
millionQuizData:clearTimeState()
super.clear(a)
end end)
_R("game/modules/millionQuiz/MillionQuizProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
millionQuizData=g.mainData.millionQuizData
_B(_M,"ins",951,"parseData",36) end)
_R("game/modules/millionQuiz/MillionQuizRedBagPanel",function(...) module(...,_SU"BasePanel",_PS)
millionQuizData=g.mainData.millionQuizData
millionQuizProxy=_RM("millionQuiz.MillionQuizProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=UIEffectUtil.FrameRate
ARM_PATH1="envelope/"
ENVELOPE_FLASH_ARM="qianghongbaoTX_changtai"
ENVELOPE_STAR_ARM="qianghongbaoTX_changtai_xing"
ARM_PATH2="copy/"
ENVELOPE_LOOP_ARM="zhandoushengliTX_hengfu_guang"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_millionQuiz_redPacket")
a:addWidget(a.panel)
a:loadRes()
a:initComp()
a:regNote()
a:setDataToUI()
a:setBlackBg()
end
function initComp(a)
a.chapterLab=a.panel:getUIByName("Panel_touch")
a.envelopeBackPnl=a.panel:getUIByName("Panel_envelopeBack")
a.envelopeImg=a.panel:getUIByName("Image_envelope")
local b
a:addFlashArm()
a:addLoopArm()
a:addStarArm()
AudioEngine.playEffectByID(g.soundConst.SOUND_RANKLIST_PRAISE)
a.envelopeBackPnl:setScale(0.1)
a.envelopeBackPnl:runAction(CCScaleTo:create(10/FrameRate,1))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"addFlashArm",5193,"addStarArm",5200,"addLoopArm",5196)
function setDataToUI(a)AudioEngine.playEffectByID(98)end
_B(_M,"loadRes",5304,"removeRes",5306,"regNote",2,"removeNote",2,"createTabSound",2006)
function createTabEvent(a)
local b={}
b["Panel_touch"]=
function()
millionQuizData:sendRobRedBag()
end
return b
end
function getName(a)return g.panelNameConst.millionQuizRedBagPanel end
_B(_M,"clear",1679) end)
_R("game/modules/millionQuiz/MillionQuizRevivePanel",function(...) module(...,_SU"BasePanel",_PS)
millionQuizData=g.mainData.millionQuizData
millionQuizProxy=_RM("millionQuiz.MillionQuizProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=UIEffectUtil.FrameRate
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a,b)
millionQuizProxy:checkDataAvialable(function(...)a:initPanel()end)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_millionQuiz_fuhuo")
a:addWidget(a.panel)
a:loadRes()
a:initComp()
a:regNote()
a:setDataToUI()
end
function initComp(a)
a.confirmBtn=a.panel:getUIByName("Button_confirm")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
a.reviveTimeLab=a.panel:getUIByName("Label_reviveTime")
a.reviveTimesLab=a.panel:getUIByName("Label_reviveTimes")
a.costLab=a.panel:getUIByName("Label_cost")
a.reviveTimer=LessTimeLabelAdapter:new()
a.reviveTimer:regInfo(a.reviveTimeLab,millionQuizData.createTimeStr,millionQuizData)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
local b=millionQuizData:getSData()
local c=b.resurgence[millionQuizData.revive_num+1]
local d=g.timeManager:getServerTime()
local e=millionQuizData
a.reviveTimesLab:setText(millionQuizData.reviveMax-millionQuizData.revive_num)
a.costLab:setText(c)
a.cost=c
a.reviveTimer:setLessTime(e.stateTb[e.phase-1]+e.progress*(b.time+b.interval)-d)
end
_B(_M,"loadRes",2,"removeRes",2,"regNote",2,"removeNote",2,"createTabSound",3348)
function createTabEvent(a)
local b={}
b["Button_confirm"]=
function()
millionQuizData:sendRevive(a.cost,function(...)
a:close()
end)
end
b["Button_cancel"]=
function()
a:close()
g.moduleManager.close(g.panelNameConst.millionQuizAnswerPanel)
if millionQuizData.answers>0 then
g.moduleManager.open(g.panelNameConst.millionQuizCompletePanel)
end
end
return b
end
function getName(a)return g.panelNameConst.millionQuizRevivePanel end
function clear(a)
a.reviveTimer:dispose()
a:removeNote()
a:removeRes()
super.clear(a)
end end)
_R("game/modules/millionQuiz/MillionQuizRewardPreItem",function(...) module(...,_SU"BaseListViewCell",_PS)POS_CONST={60,66}
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_millionQuiz_rewardPreview_item")
a:addChild(a.panel)
a.rankLab=a.panel:getUIByName("Label_rank")
a.rewardLV=a.panel:getUIByName("ListView_rewards")
end
function setData(a,b,c)
super.setData(a,b,c)
for d,e in ipairs(b.reward)do
rewardIcon=g.priceIconFactory:createIconByTable(e,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local f=g.priceIconFactory:getNameByTable(e)
local h=g.priceIconFactory:getPriceQualityByTypeAndID(e[1],e[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
a.rankLab:setText(b.name)
end
_B(_M,"clearData",1284,"dispose",224) end)
_R("game/modules/millionQuiz/MillionQuizRewardPrePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MillionQuizRewardPreItem=_RM"millionQuiz.MillionQuizRewardPreItem"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_millionQuiz_rewardPreview")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_reward")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,MillionQuizRewardPreItem,168,0,1,755,0)
local c=#g.databaseManager.millionQuizRewardReader:getAllIds()
local d={}
for e=1,c do
d[e]=g.databaseManager.millionQuizRewardReader:getRowById(c+1-e)
end
a.rewardLVA:resetData(d)
end
function getName(a)return g.panelNameConst.millionQuizRewardPrePanel end
_B(_M,"clear",2254) end)
