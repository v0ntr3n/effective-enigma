local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/gameMaster/GameMasterAnswerItem",function(...) module(...,_SU"BaseListViewCell",_PS)
GameMasterProxy=_RM"gameMaster.GameMasterProxy"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_gameMaster_item")
a:addChild(a.panel)
a.queName=a.panel:getUIByName("Label_queName")
a.queTime=a.panel:getUIByName("Label_queTime")
a.question=a.panel:getUIByName("Label_question")
a.ansTime=a.panel:getUIByName("Label_ansTime")
a.answer=a.panel:getUIByName("Label_answer")
a.queName:setText(g.mainData.userdata.uname)
end
function setData(a,b)
a.queTime:setText(os.date(lang("GM_1"),b.create_time))
a.queName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.mainData.herosData:getMajorHeroInfo():getQuality())))
local c
if b.reply_time==0 then
c=""
else
c=os.date(lang("GM_1"),b.reply_time)
end
a.ansTime:setText(c)
a.question:setText(b.question)
if b.answer==""then
a.answer:setText(lang("GM_2"))
else
a.answer:setText(b.answer)
end
end end)
_R("game/modules/gameMaster/GameMasterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GameMasterAnswerItem=_RM"gameMaster.GameMasterAnswerItem"
GameMasterProxy=_RM"gameMaster.GameMasterProxy"
TabButtonList=_RU"TabButtonList"
EditBox=_RU"EditBox"
GameMasterData=g.mainData.gameMasterData
INPUTBOX_POS={x=0,y=0,w=460,h=180}
PANEL_COMP_POS={x=-270,y=-227}
function ctor(a,b,c)
super.ctor(a,b)
a.submitComp={}
a.checkAnswerComp={}
a.gameMasterProxy=GameMasterProxy:ins()
GameMasterData:setRedPoint(false)
local d=function()
a.gameMasterProxy:checkDataAvialable(function()a:initPanel()end)
end
GameMasterData:myGetQueData(d)
end
function initPanel(a)
regNotification(g.noteConst.GAMEMASTER_SEND_QUESTION,a.onSendQuestion,a)
a.panel=g.baseJsonUI:new("UI_gameMaster_main")
a.bgImg=a.panel:getUIByName("Image_bg")
a.title=a.panel:getUIByName("Label_title")
a.submitComp.panel=g.baseJsonUI:new("UI_gameMaster_submit")
a.checkAnswerComp.panel=g.baseJsonUI:new("UI_gameMaster_checkAnswer")
a:addWidget(a.panel)
a.bgImg:addChild(a.submitComp.panel)
a.submitComp.panel:setPosition(ccp(PANEL_COMP_POS.x,PANEL_COMP_POS.y))
a.bgImg:addChild(a.checkAnswerComp.panel)
a.checkAnswerComp.panel:setPosition(ccp(PANEL_COMP_POS.x,PANEL_COMP_POS.y))
g.util.addLabelStrokeHex(a.title,"2d1a08",1)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
a.submitBtn=a.panel:getUIByName("Button_submit")
a.checkAnswerBtn=a.panel:getUIByName("Button_checkAnswer")
a.funcTabButtons=TabButtonList:new()
local b={}
b[a.submitBtn]=function()a:funcBtnsHandler(1)end
b[a.checkAnswerBtn]=function()a:funcBtnsHandler(2)end
a.funcTabButtons:setAllDefaultSound()
a.funcTabButtons:setButtons(b)
a.submitComp.enquiryTypeBtn=a.submitComp.panel:getUIByName("Button_enquiry")
a.submitComp.bugTypeBtn=a.submitComp.panel:getUIByName("Button_bug")
a.submitComp.complaintTypeBtn=a.submitComp.panel:getUIByName("Button_complaint")
a.submitComp.suggestTypeBtn=a.submitComp.panel:getUIByName("Button_suggest")
a.submitComp.sendBtn=a.submitComp.panel:getUIByName("Button_send")
a.submitComp.inputBg=a.submitComp.panel:getUIByName("Image_contentBg")
a.submitComp.typeTabButtons=TabButtonList:new()
local c={}
c[a.submitComp.enquiryTypeBtn]=function()a.gameMasterProxy.sendType=1 end
c[a.submitComp.bugTypeBtn]=function()a.gameMasterProxy.sendType=2 end
c[a.submitComp.complaintTypeBtn]=function()a.gameMasterProxy.sendType=3 end
c[a.submitComp.suggestTypeBtn]=function()a.gameMasterProxy.sendType=4 end
a.submitComp.typeTabButtons:setAllDefaultSound()
a.submitComp.typeTabButtons:setButtons(c)
a:initInputComp()
answerLV=a.checkAnswerComp.panel:getUIByName("ListView_answer")
answerLV:setDirection(1)
answerLV:setTouchEnabled(true)
answerLV:setBounceEnabled(true)
a.checkAnswerComp.answerLVA=ListViewWithBaseCellAdapter:new()
a.checkAnswerComp.answerLVA:regUI(answerLV,GameMasterAnswerItem,270,0,1,520,0)
a.funcTabButtons:setDefaultSelect(a.submitBtn)
a:funcBtnsHandler(1)
a.submitComp.typeTabButtons:setDefaultSelect(a.submitComp.enquiryTypeBtn)
a.gameMasterProxy.sendType=1
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function initInputComp(a)
local b=CCSizeMake(INPUTBOX_POS.w,INPUTBOX_POS.h)
local c=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a.submitComp.inputBox=EditBox:new(b,nil,true)
a.submitComp.inputBox:setPlaceHolder(lang("GM_3"))
a.submitComp.inputBox:setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))
a.submitComp.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.submitComp.inputBox:setMaxLength(40)
a.submitComp.inputBox:setAnchorPoint(CCPoint(0.5,0.5))
a.submitComp.inputBox:setPosition(ccp(INPUTBOX_POS.x,INPUTBOX_POS.y))
a.submitComp.inputBg:addNode(a.submitComp.inputBox)
end
function funcBtnsHandler(a,b)
if b==1 then
a.submitComp.panel:setVisible(true)
a.checkAnswerComp.panel:setVisible(false)
a.submitComp.inputBox:setPosition(ccp(INPUTBOX_POS.x,INPUTBOX_POS.y))
else
a.submitComp.panel:setVisible(false)
a.checkAnswerComp.panel:setVisible(true)
a.submitComp.inputBox:setPosition(ccp(INPUTBOX_POS.x+g.config.fixSize.width,INPUTBOX_POS.y))
a.checkAnswerComp.answerLVA:resetData(GameMasterData._questionData)
end
end
function onSendQuestion(a)a.submitComp.inputBox:setText("")end
function createTabEvent(a)
local b={}
b["Button_send"]=
function()
local b=a.submitComp.inputBox:getText()
a.gameMasterProxy:sendQuestion(b)
end
return b
end
_B(_M,"createTabSound",1969)
function clear(a)
removeNotification(g.noteConst.GAMEMASTER_SEND_QUESTION,a)
if a.checkAnswerComp.answerLVA then
a.checkAnswerComp.answerLVA:dispose()
end
super.clear(a)
end
function getName(a)return g.panelNameConst.gameMasterPanel end end)
_R("game/modules/gameMaster/GameMasterProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
sendType=nil
GameMasterData=g.mainData.gameMasterData
PANEL_TYPE_2_SDK_TYPE={
"4","1","2","3"
}
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.canSend=true end
_B(_M,"restartTimer",4328)
function sendQuestion(a,b)
if b==""then
g.alertSuspend:showAlert(lang("GM_4"))
return
elseif not a.canSend then
g.alertSuspend:showAlert(lang("GM_5"))
return
end
local c=function(b)
if b.ret=="ok"then
a:restartTimer()
local c=b.msg
c.create_time=g.timeManager:getServerTime()
c.reply_time=0
table.insert(GameMasterData._questionData,GameMasterData._ansNum+1,c)
g.alertSuspend:showAlert(lang("GM_6"))
sendNotification(g.noteConst.GAMEMASTER_SEND_QUESTION)
else
g.alertSuspend:showAlert(lang("GM_7"))
Logger.showFatal(string.format(lang("GM_8"),g.util:tableToString(b)))
end
end
local d={
action="question",
content=b,
class_id=PANEL_TYPE_2_SDK_TYPE[a.sendType]
}
g.SDKUtil.question(c,d)
end end)
