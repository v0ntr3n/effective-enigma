local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/chat/ChatFaceItem",function(...) module(...,_SU"BaseListViewCell",_PS)
CHATPROXY=_RM("chat.ChatProxy"):ins()
CHATCONST=g.chatConst
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_chat_faceItem")
a:addChild(a.panel)
a.faceImg=a.panel:getUIByName("Image_face")
end
function setData(a,b,c)
super.setData(a,b,c)
a.faceImg:loadTexture(string.format("%sexpression/%d.png",g.resPathConst.GameImage,b))
a.faceImg:addTouchEventListener(
function(a,c)
if c==TOUCH_EVENT_BEGAN then
a:setScale(1.2)
elseif c==TOUCH_EVENT_ENDED then
a:setScale(1.0)
sendNotification(g.noteConst.CHAT_ADD_FACE,{faceId=b})
elseif c==TOUCH_EVENT_CANCELED then
a:setScale(1.0)
end
end
)
end end)
_R("game/modules/chat/ChatFacePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatProxy=_RM("chat.ChatProxy"):ins()
TabButtonList=_RU"TabButtonList"
ChatFaceItem=_RM"chat.ChatFaceItem"
FACEPOSCONST={x=-254,y=26,w=48,h=48,xDiff=50,yDiff=57,numOfX=11,numOfY=3}
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_chat_facePanel")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
a:setOutSideClose(true)
local b=a.panel:getUIByName("ListView_expression")
a.normalBtn=a.panel:getUIByName("Button_type_normal")
a.VIPBtn=a.panel:getUIByName("Button_type_VIP")
a.specialBtn=a.panel:getUIByName("Button_type_special")
a.normalBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.VIPBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.specialBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.normalBtn:setTitleOffsetPosition(ccp(0,0))
a.VIPBtn:setTitleOffsetPosition(ccp(0,0))
a.specialBtn:setTitleOffsetPosition(ccp(0,0))
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.faceLVA=ListViewWithBaseCellAdapter:new()
a.faceLVA:regUI(b,ChatFaceItem,48,2,10,48,2)
a.tabButtons=TabButtonList:new()
local c={}
c[a.normalBtn]=function()a:tabsBtnHandler(1)end
c[a.VIPBtn]=function()a:tabsBtnHandler(2)end
c[a.specialBtn]=function()a:tabsBtnHandler(3)end
a.tabButtons:setButtons(c)
a.tabButtons:setButtonTitleColor(ccc3(0xff,0xf1,0xd2),ccc3(0xff,0xff,0xff))
a.tabButtons:setDefaultSelect(a.normalBtn)
a:tabsBtnHandler(1)
a.VIPBtn:setVisible(false)
a.specialBtn:setVisible(false)
end
function tabsBtnHandler(a,b)
if b==1 then
a.faceData={}
for c=1,28 do
a.faceData[c]=c
end
a.faceLVA:resetData(a.faceData)
end
end
function getName(a)return g.panelNameConst.chatFacePanel end
function clear(a)
if a.faceLVA then
a.faceLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/chat/ChatItem",function(...) module(...,_SU"BaseListViewCell",_PS)
EnEnvelopeProxy=_RM("envelope.EnEnvelopeProxy"):ins()
HeadIcon=_RU"headIcon.headIcon"
RichTextConst=g.richTextConst
ChatProxy=_RM("chat.ChatProxy"):ins()
CHATCONST=g.chatConst
POSCONST={
PROFILE={
x=10,
y=5,
width=70,
height=70
},
MSG={
x=90,
y=40,
width=g.config.fixSize.width,
height=22
},
YUYINFRAME={
x=88,
y=-15,
width=g.config.fixSize.width,
height=22
}
}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_chat_chatItem")
a.profilePnl=a.panel:getUIByName("Panel_profile")
a:addChild(a.panel)
end
function setData(a,b)
local c=b.user_info
local d=b.message
local e=HeadIcon:new()
local f={
utid=c.utid,
size=70,
quality=c.quality,
fashionId=c.dress_id,
frameId=c.avatar_id,
title_id=c.title_id,
}
e:setData(f)
a:addUserHead(e)
local h=function(a,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
if d.channel==CHATCONST.CHAT_TAB_TIMEMACHINE then
if not g.mainData.timeMachineData.is_init_tm then
g.alertSuspend:showAlert(lang("translate_4421"))
else
g.moduleManager.open(g.panelNameConst_TM.crossServerFriendInfoPanel,b.user_info)
end
elseif d.channel==4 or d.channel==9 or d.channel==8 or d.channel==11 or d.channel==12 then
g.moduleManager.open(g.panelNameConst.crossServerFriendInfoPanel,b.user_info)
else
g.moduleManager.open(g.panelNameConst.friendMorePanel,b.user_info)
end
end
end
if d.channel==CHATCONST.CHAT_TAB_TIMEMACHINE then
if g.mainData.timeMachineData.is_init_tm and c.uid==g.mainData_TM.userdata.uid and(not c.server_id or c.server_id==g.mainData_TM.userdata.server_id)then
a.profilePnl:setTouchEnabled(false)
else
a.profilePnl:setTouchEnabled(true)
a.profilePnl:addTouchEventListener(function(a,b)
if h then h(a,b)end
end)
end
else
if c.uid==g.mainData.userdata.uid and(not c.server_id or c.server_id==g.mainData.userdata.server_id)then
a.profilePnl:setTouchEnabled(false)
else
a.profilePnl:setTouchEnabled(true)
a.profilePnl:addTouchEventListener(function(a,b)
if h then h(a,b)end
end)
end
end
local i={}
local j={}
j.type=RichTextConst.TYPE_NORMAL_TEXT
if c.uid==g.mainData.userdata.uid then
if ChatProxy.channel==CHATCONST.CHAT_TAB_PRIVATE then
j.text=string.format(lang("chat_1"),c.toName)
j.color=ccc3(g.qualityColourConst.getColourByQualityId(c.toQuality))
else
j.text=c.uname
j.color=ccc3(g.qualityColourConst.getColourByQualityId(c.quality))
end
else
j.text=c.uname
j.color=ccc3(g.qualityColourConst.getColourByQualityId(c.quality))
end
table.insert(i,j)
if ChatProxy.channel==CHATCONST.CHAT_TAB_SUPER_MAP and c.guild_sid then
local k={}
k.type=RichTextConst.TYPE_NORMAL_TEXT
local l=c.guild_sid%10000
k.text=string.format(".s%s[%s]",l,c.cross_guild_name)
k.color=ccc3(g.qualityColourConst.getColourByQualityId(7))
table.insert(i,k)
end
if ChatProxy.channel~=CHATCONST.CHAT_TAB_TIMEMACHINE and c.vip~=0 then
local m={}
local n=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)
n:setText(c.vip)
n:setPosition(ccp(56-n:getWidth()/2,2))
a.VIPComp=a:createVIPComp()
a.VIPComp:addChild(n)
m={
type=RichTextConst.TYPE_CUSTOM,
node=a.VIPComp
}
table.insert(i,m)
end
local o={type=RichTextConst.TYPE_NORMAL_TEXT,text=":"}
table.insert(i,o)
local p,q
if d.type==CHATCONST.NORMAL_MSG then
p=ChatProxy:t_toMultiTxtTable(d.message)
for r,s in ipairs(p)do
if s.type==1 then
local t={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=s.cont
}
table.insert(i,t)
elseif s.type==2 then
local u={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(s.cont,30)
}
table.insert(i,u)
end
end
else
p=d.message
if d.type==CHATCONST.VOICE_MSG then
local v={
type=g.modelConst.MT_NORMALEFFECT,
motion_id="yuyin",
path="chat/"
}
q=g.baseJsonUI:new("UI_chat_voiceComp")
a.bubleImg=q:getUIByName("Image_buble")
a.voiceTimeLab=q:getUIByName("Label_time")
a.voiceTimeLab:setText(string.format(lang("chat_2"),math.floor(p.time/1000)))
a.yuyinArma=g.actionDisplayManager:getActionSprite(v)
a.bubleImg:addNode(a.yuyinArma)
a.yuyinArma:setPosition(ccp(POSCONST.YUYINFRAME.x,POSCONST.YUYINFRAME.y))
a.yuyinArma:setAnchorPoint(0,0)
a.yuyinArma:playArmature("stop")
local function w(b,c)
if c==TOUCH_EVENT_ENDED then
a:voiceBubleHandler(1,p.id)
end
end
a.bubleImg:addTouchEventListener(w)
local x={
type=RichTextConst.TYPE_CUSTOM,
node=q
}
table.insert(i,x)
elseif d.type==CHATCONST.BATTLE_MSG then
local y=string.format("[%s VS %s]",p.myInfo.name,p.friendInfo.name)
local z={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=y
}
table.insert(i,z)
local A=ImageView:create()
A:loadTexture(string.format("%sbutton/public_button_chakanzhanbao.png",g.resPathConst.PublicSource))
A:setAnchorPoint(ccp(0,0))
A:setTouchEnabled(true)
local B=function(a,b)
if b==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
A:setScale(1.1)
elseif b==TOUCH_EVENT_ENDED then
A:setScale(1)
g.battleManager:playFightReport(p)
elseif b==TOUCH_EVENT_CANCELED then
A:setScale(1)
end
end
A:addTouchEventListener(B)
local C={
type=RichTextConst.TYPE_CUSTOM,
node=A
}
table.insert(i,C)
elseif d.type==CHATCONST.ENVELOPE_MSG then
local D
q=g.baseJsonUI:new("UI_chat_envelopeComp")
local E=q:getUIByName("Image_buble")
local F={}
D={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=p.message
}
table.insert(F,D)
local G=Button:create()
G:loadTextureNormal(string.format("%sbutton/public_button_qianghongbao.png",g.resPathConst.PublicSource))
local function H(a,b)
if b==TOUCH_EVENT_ENDED then
EnEnvelopeProxy:openEnvelope(p.eid,ChatProxy.channel)
end
end
G:addTouchEventListener(H)
D={
type=RichTextConst.TYPE_CUSTOM,
node=G
}
table.insert(F,D)
local I={fontSize=22}
a.envelopeText=g.richTextUtil:createRichTextFromTable(F,nil,I)
local J=a.envelopeText:getContentSize()
local K={}
if J.width<=300 then
K={width=J.width,height=J.height}
else
K={width=300,height=56}
a.envelopeText:setSize(CCSizeMake(K.width,K.height))
a.envelopeText:ignoreContentAdaptWithSize(false)
end
a.envelopeText:setAnchorPoint(ccp(0,0.5))
a.envelopeText:setPosition(ccp(78,0))
E:addChild(a.envelopeText)
E:setSize(CCSizeMake(90+K.width,70))
local L={
type=RichTextConst.TYPE_CUSTOM,
node=q
}
table.insert(i,L)
elseif d.type==CHATCONST.CS_FREIGHT_MSG then
local M=d.channel==CHATCONST.CHAT_TAB_TIMEMACHINE
if p.cart_tid~=nil then
local N={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=" ["..(p.guild_name or lang("translate_3929")).."]"
}
table.insert(i,N)
N={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=p.name or lang("translate_3930"),
color=ccc3(g.qualityColourConst.getColourByQualityId(p.quality or 1))
}
table.insert(i,N)
N={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_3931")
}
table.insert(i,N)
local O=g.databaseManager.legionCrossFreightCartReader:getRowById(tonumber(p.cart_tid))
local P=O.cart_color[1]or{}
if O.cartType==4 then
N={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=O.cart_quality,
color=ccc3(P[1]or 0,P[2]or 0,P[3]or 0)
}
table.insert(i,N)
else
if O.cartType~=4 then
N={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=O.cart_quality..lang("quality"),
color=ccc3(P[1]or 0,P[2]or 0,P[3]or 0)
}
table.insert(i,N)
end
local Q=lang("ui_4607")
if O.cartType==2 then
Q=lang("ui_4608")
elseif O.cartType==3 then
Q=lang("ui_4609")
end
N={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_584")..Q
}
table.insert(i,N)
end
local R=ImageView:create()
R:loadTexture("jsonUI/uiSource/crossServer_robGrain/crossServer_robGrain_wenzi3.png")
R:setAnchorPoint(ccp(0,0))
R:setTouchEnabled(true)
local S=function(a,b)
if b==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
R:setScale(1.1)
elseif b==TOUCH_EVENT_ENDED then
R:setScale(1)
if not M then
if not g.mainData.legionCrossFreightData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_4193"))
return
end
g.moduleManager.open(g.sceneNameConst.legionCrossFreightScene,{
["next"]="showCartDetail",
["nextData"]={
["cart_id"]=p.cart_id,
["cart_tid"]=p.cart_tid
}
},true)
else
if not g.mainData.timeMachineData:isFunctionOpen(true)then
return
end
if not g.mainData.userdata:getTimeMachineGuildID()then
g.alertSuspend:showAlert(lang(lang("translate_4412")))
return
end
g.moduleManager.open(g.sceneNameConst_TM.legionCrossFreightScene,{
["next"]="showCartDetail",
["nextData"]={
["cart_id"]=p.cart_id,
["cart_tid"]=p.cart_tid
}
},true)
end
elseif b==TOUCH_EVENT_CANCELED then
R:setScale(1)
end
end
R:addTouchEventListener(S)
local T={
type=RichTextConst.TYPE_CUSTOM,
node=R
}
table.insert(i,T)
end
end
end
local U={fontSize=22}
a.text=g.richTextUtil:createRichTextFromTable(i,nil,U)
a.panel:addChild(a.text)
a.text:setAnchorPoint(ccp(0,0.5))
a.text:setPosition(ccp(POSCONST.MSG.x,POSCONST.MSG.y))
end
function voiceBubleHandler(a,b,c)
if true then
return
end
if b==1 then
a.yuyinArma:playArmature("run")
AudioEngine.pauseAllAudio()
g.recordUtil.playRecordBy(
c,
function(b)
AudioEngine.resumeAllAudio()
if ChatProxy._mainData.isChatPanelShow then
a:resetBuble(b,c)
end
end
)
local function d(b,d)
if d==TOUCH_EVENT_ENDED then
a:voiceBubleHandler(0,c)
end
end
a.bubleImg:addTouchEventListener(d)
else
g.recordUtil.stopPlayRecord()
a:resetBuble(1,c)
end
end
function resetBuble(a,b,c)
if a.yuyinArma then
if b==-1 then
g.alertSuspend:showAlert(lang("chat_3"))
end
a.yuyinArma:playArmature("stop")
local function d(b,d)
if d==TOUCH_EVENT_ENDED then
a:voiceBubleHandler(1,c)
end
end
a.bubleImg:addTouchEventListener(d)
end
end
function clearData(a)
if a.yuyinArma~=nil then
a.yuyinArma:dispose()
a.yuyinArma=nil
end
if a.text~=nil then
a.text:removeFromParentAndCleanup(true)
a.text=nil
end
a:removeUserHead()
super.clearData(a)
end
function createVIPComp(a)
local b=Layout:create()
b:setSize(CCSizeMake(70,26))
local c=ImageView:create()
c:loadTexture(string.format("%sicon/public_icon_vipBig.png",g.resPathConst.PublicSource))
c:setSize(CCSizeMake(40,22))
c:setPosition(ccp(26,13))
c:ignoreContentAdaptWithSize(false)
b:addChild(c)
return b
end
function addUserHead(a,b)
a.profile=b
if a.profile then
a.profile:setPosition(ccp(35,35))
a.profilePnl:addChild(a.profile)
end
end
_B(_M,"removeUserHead",3476)
function dispose(a)
if a.yuyinArma~=nil then
a.yuyinArma:dispose()
a.yuyinArma=nil
end
super.dispose(a)
end end)
_R("game/modules/chat/ChatMainComponent",function(...) module(...,_SU"BaseUI",_PS)
ChatProxy=_RM("chat.ChatProxy"):ins()
ChatConst=g.chatConst
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatMainItem=_RM"chat.ChatMainItem"
FrameRate=60
function ctor(a,...)
super.ctor(a,options,...)
a.panel=g.baseJsonUI:new("UI_chat_mainItem")
a:addChild(a.panel)
a:initUI()
end
_B(_M,"initUI",819)
function initComp(a)
a.chatLV=a.panel:getUIByName("ListView_chat")
a.chatBgImg=a.panel:getUIByName("Image_chatBg")
a.touchImg=a.panel:getUIByName("Image_touch")
a.chatLV:setDirection(SCROLLVIEW_DIR_VERTICAL)
a.chatLVA=ListViewWithBaseCellAdapter:new()
a.chatLVA:regUI(a.chatLV,ChatMainItem,54,5,1,220,0)
a.chatLVA:resetData(ChatProxy._showData)
a.chatLVA:jumpToPercent(100)
a.touchImg:addTouchEventListener(
function(a,b)
if b==TOUCH_EVENT_ENDED then
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_15,true)then
g.moduleManager.open(g.panelNameConst.chatPanel)
end
end
end
)
a.chatBgImg:setScale(0)
end
_B(_M,"onReceiveMainMSG",7558)
function onOpenClosePanel(a)a.panel:setVisible(not ChatProxy._mainData.isChatPanelShow)end
_B(_M,"createInstance",248,"dispose",993)
function regNote(a)
regNotification(g.noteConst.CHAT_RECEIVE_MAIN_MSG,a.onReceiveMainMSG,a)
regNotification(g.noteConst.CHAT_OPEN_CLOSE_PANEL,a.onOpenClosePanel,a)
end
function removeNote(a)
removeNotification(g.noteConst.CHAT_RECEIVE_MAIN_MSG,a)
removeNotification(g.noteConst.CHAT_OPEN_CLOSE_PANEL,a)
end end)
_R("game/modules/chat/ChatMainItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ChatProxy=_RM("chat.ChatProxy"):ins()
CHATCONST=g.chatConst
RichTextConst=g.richTextConst
_SIZECONST={w=220,h=54}
POSCONST={
YUYINFRAME={
x=88,
y=-15,
width=g.config.fixSize.width,
height=22
}
}
MSGLENGTH=18
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(_SIZECONST.w,_SIZECONST.h))
a.nameLab=Label:create()
a.nameLab:setFontSize(22)
a.nameLab:ignoreContentAdaptWithSize(true)
a.nameLab:setAnchorPoint(ccp(0,1))
a.nameLab:setPosition(ccp(0,_SIZECONST.h))
a.nameLab:setTouchEnabled(false)
a:addChild(a.nameLab)
end
function setData(a,b,c)
local d=b.user_info
local e=b.message
a.nameLab:setText(string.format("%s:",d.uname))
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
local f=a.nameLab:getContentSize()
if a.richText~=nil then
a.richText:removeFromParentAndCleanup(true)
a.richText=nil
end
a.richText=RichText:create()
local h,i
local j={}
if e.type==CHATCONST.NORMAL_MSG then
local k=ChatProxy:t_toMultiTxtTable(e.message)
local l=ChatProxy:getFixedLengthTextTb(k,MSGLENGTH)
for m,n in ipairs(l)do
if n.type==1 then
local o={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=n.cont
}
table.insert(j,o)
elseif n.type==2 then
local p={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(n.cont,22)
}
table.insert(j,p)
end
end
else
h=e.message
if e.type==CHATCONST.VOICE_MSG then
local q={
type=g.modelConst.MT_NORMALEFFECT,
motion_id="yuyin",
path="chat/"
}
i=g.baseJsonUI:new("UI_chat_voiceComp")
a.bubleImg=i:getUIByName("Image_buble")
a.voiceTimeLab=i:getUIByName("Label_time")
a.voiceTimeLab:setText(string.format(lang("chat_4"),math.floor(h.time/1000)))
local r=i:getSize()
i:setSize(CCSize(r.width,r.height-2))
a.bubleImg:setPosition(ccp(0,5))
a.yuyinArma=g.actionDisplayManager:getActionSprite(q)
a.yuyinArma:setTouchEnabled(false)
a.bubleImg:addNode(a.yuyinArma)
a.yuyinArma:setPosition(ccp(POSCONST.YUYINFRAME.x,POSCONST.YUYINFRAME.y))
a.yuyinArma:setAnchorPoint(0,0)
a.yuyinArma:playArmature("stop")
local s={
type=RichTextConst.TYPE_CUSTOM,
node=i
}
table.insert(j,s)
elseif e.type==CHATCONST.BATTLE_MSG then
local t=string.format("%s VS %s",h.myInfo.name,h.friendInfo.name)
local u=ChatProxy:t_toMultiTxtTable(t)
local v=ChatProxy:getFixedLengthTextTb(u,MSGLENGTH)
for w,x in ipairs(v)do
if x.type==1 then
local y={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=x.cont
}
table.insert(j,y)
elseif x.type==2 then
local z={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(x.cont,22)
}
table.insert(j,z)
end
end
elseif e.type==CHATCONST.ENVELOPE_MSG then
local A={{type=g.richTextConst.TYPE_NORMAL_TEXT,cont=lang("chat_5")},color=ccc3(unpack(g.qualityColourConst.QUALITY_COLOUR_RED))}
for B,C in ipairs(A)do
if C.type==1 then
local D={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=C.cont
}
table.insert(j,D)
end
end
end
end
local E={fontSize=22}
a.richText=g.richTextUtil:createRichTextFromTable(j,CCSize(_SIZECONST.w,_SIZECONST.h/2),E)
a.richText:setPosition(ccp(0,0))
a.richText:setAnchorPoint(ccp(0,0))
a.richText:setTouchEnabled(false)
a:addChild(a.richText)
end end)
_R("game/modules/chat/ChatPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatItem=_RM"chat.ChatItem"
ChatProxy=_RM("chat.ChatProxy"):ins()
TabButtonList=_RU"TabButtonList"
RichTextConst=g.richTextConst
FriendData=(g.mainData and g.mainData.friendData)or(g.mainData_normal and g.mainData_normal.friendData)or{bindSetter=function()end,unbindSetter=function()end,checkBlackListByUid=function()return false end}
ChatConst=g.chatConst
CHAT_INPUT_LIMIT=ChatConst.CHAT_INPUT_LIMIT
TemplateItem=_RS"item.TemplateItem"
INPUTBGCONST1={x=10,y=5,w=350,h=48}
INPUTBGCONST2={x=140,y=5,w=220,h=48}
PERSONALNAMELABELCONST={x=269,y=55}
INPUTBOXCONST1={x=5,y=4,w=INPUTBGCONST1 .w-10,h=40}
INPUTBOXCONST2={x=5,y=4,w=INPUTBGCONST2 .w-10,h=40}
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c or{channel=ChatConst.CHAT_TAB_WORLD}
if g.moduleManager:getCurrentSceneName()==g.sceneNameConst.superMapScene then
ChatProxy:initData(function()
ChatProxy:superMapGet(function()
a:initPanel()
end)
end)
elseif g.moduleManager:getCurrentSceneName()==g.sceneNameConst.superMapFodderBattleScene then
ChatProxy:initData(function()
ChatProxy:fodderBattleGet(function()
a:initPanel()
end)
end)
else
ChatProxy:initData(function(...)a:initPanel()end)
end
g.stat.sendStat(g.pointConst.CHAT_ENTER)
end
function initPanel(a)
a:regNote()
a.panel=g.baseJsonUI:new("UI_chat_mainPanel")
a:initComp()
a:addWidget(a.panel)
ChatProxy:openClosePanel(true)
end
function initComp(a)
local b=a.panel:getUIByName("Button_close")
a.listViewButton=a.panel:getUIByName("ListView_show")
a.uiButton=g.baseJsonUI:new("UI_chat_mainPanel_cell")
local c=a.uiButton:getSize()
a.listViewButton:pushBackCustomItem(a.uiButton)
a.worldBtn=a.uiButton:getUIByName("Button_world")
a.unionBtn=a.uiButton:getUIByName("Button_union")
a.crossServerBtn=a.uiButton:getUIByName("Button_CrossServer")
a.chatCrossServerBtn=a.uiButton:getUIByName("Button_Server_chat")
a.superMapBtn=a.uiButton:getUIByName("Button_clanContend")
a.fodderBattleBtn=a.uiButton:getUIByName("Button_clanContend_fb")
a.privateBtn=a.uiButton:getUIByName("Button_private")
a.timeMachineBtn=a.uiButton:getUIByName("Button_timeMachineBtn")
a.worldRP=a.uiButton:getUIByName("Image_worldRP")
a.unionRP=a.uiButton:getUIByName("Image_unionRP")
a.crossServerRP=a.uiButton:getUIByName("Image_CrossServerRed")
a.chatCrossServerRP=a.uiButton:getUIByName("Image_ServerChatRed")
a.superMapRP=a.uiButton:getUIByName("Image_clanContendRP")
a.fodderBattleRP=a.uiButton:getUIByName("Image_clanContend_fbRP")
a.privateRP=a.uiButton:getUIByName("Image_privateRP")
a.timeMachineRP=a.uiButton:getUIByName("Image_timeMachineRP")
a.worldRP:setVisible(false)
a.unionRP:setVisible(false)
a.crossServerRP:setVisible(false)
a.timeMachineRP:setVisible(false)
a.chatCrossServerRP:setVisible(false)
a.superMapRP:setVisible(false)
a.fodderBattleRP:setVisible(false)
a.privateRP:setVisible(false)
a.voiceBtn=a.panel:getUIByName("Button_voice")
a.expressionBtn=a.panel:getUIByName("Button_expression")
a.sendBtn=a.panel:getUIByName("Button_send")
a.voiceBtn:setVisible(false)
a.titleLab=a.panel:getUIByName("Label_title")
a.voicePnl=a.panel:getUIByName("Panel_voice")
a.startSpeakBtn=a.panel:getUIByName("Button_startSpeak")
a.voiceBtn:setVisible(false)
a.inputPnl=a.panel:getUIByName("Panel_input")
a.inputBgImg=a.panel:getUIByName("Image_inputBg")
a.privateNameLab=a.panel:getUIByName("Label_privateName")
g.util.addLabelStrokeHex(a.titleLab,"000000",1)
a.expressionBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.sendBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.worldBtn:setTitleOffsetPosition(ccp(0,5))
a.unionBtn:setTitleOffsetPosition(ccp(0,5))
a.privateBtn:setTitleOffsetPosition(ccp(0,5))
a.timeMachineBtn:setTitleOffsetPosition(ccp(0,5))
local d=a.panel:getUIByName("ListView_content")
local e={}
e.x,e.y=a.voicePnl:getPosition()
a.voicePnl:setPosition(ccp(e.x-1136,e.y))
ChatProxy.voiceMode=false
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
d:setDirection(1)
d:setTouchEnabled(true)
d:setBounceEnabled(true)
d:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_MOVED then
if d:getScrollToPercentVertical()<100 then
a.autoMove=false
else
a.autoMove=true
end
end
end
)
local f=g.config
if(g.layerManager.is_need_selfAdaptation_bg)then
local h=f.visibleSize.height
local i=h*g.layerManager.selfAdaptation_scaleX
d:setSize(CCSize(f.visibleSize.width,i-121))
else
d:setSize(CCSize(f.visibleSize.width,f.visibleSize.height-121))
end
a.chatContentLVA=ListViewWithBaseCellAdapter:new()
a.chatContentLVA:regUI(d,ChatItem,80,5,1,g.config.fixSize.width,0)
a.channelIdToButton={}
a.channelIdToButton[ChatConst.CHAT_TAB_WORLD]=a.worldBtn
a.channelIdToButton[ChatConst.CHAT_TAB_GUILD]=a.unionBtn
a.channelIdToButton[ChatConst.CHAT_TAB_GUILD_CROSS_SERVER]=a.crossServerBtn
a.channelIdToButton[ChatConst.CHAT_TAB_TIMEMACHINE]=a.timeMachineBtn
a.channelIdToButton[ChatConst.CHAT_TAB_CHAT_CROSS_SERVER]=a.chatCrossServerBtn
a.channelIdToButton[ChatConst.CHAT_TAB_SUPER_MAP]=a.superMapBtn
a.channelIdToButton[ChatConst.CHAT_TAB_FODDER_BATTLE]=a.fodderBattleBtn
a.channelIdToButton[ChatConst.CHAT_TAB_PRIVATE]=a.privateBtn
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local j={}
j[a.worldBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_WORLD)end
j[a.unionBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_GUILD)end
j[a.crossServerBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_GUILD_CROSS_SERVER)end
j[a.timeMachineBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_TIMEMACHINE)end
j[a.chatCrossServerBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_CHAT_CROSS_SERVER)end
j[a.superMapBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_SUPER_MAP)end
j[a.fodderBattleBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_FODDER_BATTLE)end
j[a.privateBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_PRIVATE)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(j)
a.tabButtons:setBtnList({a.worldBtn,a.unionBtn,a.crossServerBtn,a.timeMachineBtn,a.chatCrossServerBtn,a.superMapBtn,a.fodderBattleBtn,a.privateBtn})
local k={false,false,false,false,false,false,false}
if g.mainData.userdata.cross_guild_close or not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_210)then
k[3]=true
k[6]=true
c.width=c.width-260
end
if not g.mainData.timeMachineData:isOpen()then
k[4]=true
end
if g.moduleManager:getCurrentSceneName()~=g.sceneNameConst.superMapScene then
k[6]=true
c.width=c.width-130
end
if g.mainData.userdata.cross_guild_close or not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_210)then
k[5]=true
c.width=c.width-130
end
if g.moduleManager:getCurrentSceneName()~=g.sceneNameConst.superMapFodderBattleScene then
k[7]=true
c.width=c.width-130
end
a.uiButton:setSize(c)
a.tabButtons:setBtnVisible(k)
local l=ChatProxy._mainData.redState
if l.private then
a.privateRP:setVisible(true)
elseif l.guild then
a.unionRP:setVisible(true)
end
if l.guildCrossServer then
a.crossServerRP:setVisible(true)
end
if l.timeMachine then
a.timeMachineRP:setVisible(true)
end
if l.chatCrossServer then
a.chatCrossServerRP:setVisible(true)
end
if l.superMap then
a.superMapRP:setVisible(true)
end
a.tabButtons:setDefaultSelect(a.channelIdToButton[a.initData.channel])
a:tabsBtnHandler(a.initData.channel)
if a.initData.channel==ChatConst.CHAT_TAB_FODDER_BATTLE then
g.util:performWithDelay(a.listViewButton,
function()
a.listViewButton:jumpToPercentHorizontal(100)
end,0.01)
end
a.initData.channel=nil
a.voiceShader={}
local function m(b,c)
local d,e=b,c
if type(b)=="string"then e,d=b,c end
if e==TOUCH_EVENT_BEGAN then
a.startSpeakBtn:setColor(ccc3(0x66,0x66,0x66))
a.voiceShader.panel=g.baseJsonUI:new("UI_chat_voiceShader")
a.panel:addChild(a.voiceShader.panel)
a.voiceShader.recordPnl=a.voiceShader.panel:getUIByName("Panel_record")
a.voiceShader.cancelPnl=a.voiceShader.panel:getUIByName("Panel_cancel")
a.voiceShader.cancelPnl:setVisible(false)
AudioEngine.pauseAllAudio()
a.voiceShader.volumeSprite=CCSprite:create(string.format("%schat/chat_volume.png",g.resPathConst.UiSource))
a.voiceShader.volumeBar=a:createProgressBar(a.voiceShader.volumeSprite,0)
a.voiceShader.volumeBar:setPosition(ccp(136,100))
a.voiceShader.recordPnl:addNode(a.voiceShader.volumeBar)
a.volumeTimer=g.timerManager:addTimer(0.2,function(...)a:refreshVolume()end,nil,0,nil,nil,0)
elseif e==TOUCH_EVENT_MOVED then
local f=tolua.cast(d:getTouchMovePos(),"CCPoint")
if(a.startSpeakBtn:hitTest(f)and a.startSpeakBtn:clippingParentAreaContainPoint(f))then
a.voiceShader.cancelPnl:setVisible(false)
a.voiceShader.recordPnl:setVisible(true)
else
a.voiceShader.cancelPnl:setVisible(true)
a.voiceShader.recordPnl:setVisible(false)
end
elseif e==TOUCH_EVENT_ENDED then
a:recordEndHandler()
AudioEngine.resumeAllAudio()
elseif e==TOUCH_EVENT_CANCELED then
a:recordEndHandler()
AudioEngine.resumeAllAudio()
end
end
a.startSpeakBtn:addTouchEventListener(m)
end
function createTabEvent(a)
local b={}
b["Button_close"]=
function()
g.moduleManager.close(a:getName())
end
b["Button_voice"]=
function()
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2218"),lang("friend_18"),nil)
return
end
a:voiceBtnHandler(true)
end
b["Button_expression"]=
function()
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2218"),lang("friend_18"),nil)
return
end
g.moduleManager.open(g.panelNameConst.chatFacePanel)
end
b["Button_send"]=
function()
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2218"),lang("friend_18"),nil)
return
end
a:sendHandler()
end
return b
end
_B(_M,"createTabSound",5107,"recordEndHandler",5365,"refreshVolume",2,"createProgressBar",5410)
function tabsBtnHandler(a,b)
local c=ChatProxy._mainData.redState
local d=ChatProxy._mainData.redPoint
local e,f
if b==ChatConst.CHAT_TAB_WORLD then
e=ChatProxy._worldData
f=lang("chat_8")
elseif b==ChatConst.CHAT_TAB_GUILD then
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("chat_9"))
end
e=ChatProxy._guildData
f=lang("chat_10")
if c.guild==true then
c.guild=false
d.guild:clearState()
a.unionRP:setVisible(false)
end
elseif b==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang(lang("translate_3578")))
end
e=ChatProxy._guildCrossServerData
f=lang("ui_4183")
if c.guildCrossServer==true then
c.guildCrossServer=false
d.guildCrossServer:clearState()
a.crossServerRP:setVisible(false)
end
elseif b==ChatConst.CHAT_TAB_TIMEMACHINE then
if not g.mainData.timeMachineData:isFunctionOpen(true)then
return
end
if not g.mainData.userdata:getTimeMachineGuildID()then
g.alertSuspend:showAlert(lang(lang("translate_4412")))
end
e=ChatProxy._timeMachineData
f=lang("ui_4987")
if c.timeMachine==true then
c.timeMachine=false
d.timeMachine:clearState()
a.timeMachineRP:setVisible(false)
end
elseif b==ChatConst.CHAT_TAB_CHAT_CROSS_SERVER then
e=ChatProxy._chatCrossServerData
f=lang("ui_4352")
if c.chatCrossServer==true then
c.chatCrossServer=false
d.chatCrossServer:clearState()
a.chatCrossServerRP:setVisible(false)
end
elseif b==ChatConst.CHAT_TAB_SUPER_MAP then
e=ChatProxy._superMapData
f=lang("ui_4201")
if c.superMap==true then
c.superMap=false
d.superMap:clearState()
a.superMapRP:setVisible(false)
end
elseif b==ChatConst.CHAT_TAB_FODDER_BATTLE then
e=ChatProxy._fodderBattleData
f=lang("ui_5219")
if c.fodderBattle==true then
c.fodderBattle=false
d.fodderBattle:clearState()
a.fodderBattleRP:setVisible(false)
end
elseif b==ChatConst.CHAT_TAB_PRIVATE then
e=ChatProxy._privateData
f=lang("chat_11")
if c.private==true then
c.private=false
d.private:clearState()
a.privateRP:setVisible(false)
end
end
ChatProxy.channel=b
a.autoMove=true
a.titleLab:setText(string.format(lang("chat_12"),f))
a:voiceBtnHandler(false)
a:refreshInputComp()
a.chatContentLVA:setDataAndJumpToPercent(e,100)
end
function refreshInputComp(a)
if a.mainInputField then
a.mainInputField:removeFromParentAndCleanup(true)
a.mainInputField=nil
end
ChatProxy.t_text=""
if ChatProxy.channel==ChatConst.CHAT_TAB_PRIVATE then
a.inputBgImg:setPosition(ccp(INPUTBGCONST2 .x,INPUTBGCONST2 .y))
a.inputBgImg:setSize(CCSize(INPUTBGCONST2 .w,INPUTBGCONST2 .h))
local b=CCSizeMake(INPUTBOXCONST2 .w,INPUTBOXCONST2 .h)
local c=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.mainInputField=CCEditBox:create(b,CCScale9Sprite:create(c,CCRect(0,0,4,4),CCRect(1,1,2,2)))
a.mainInputField:setPlaceHolder(lang("chat_13"))
a.mainInputField:setText("")
a.mainInputField:setFont("FZY4JW--GB1-0.ttf",22)
a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)
a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)
a.mainInputField:setReturnType(kKeyboardReturnTypeSend)
a.inputBgImg:addNode(a.mainInputField)
a.mainInputField:setTouchPriority(a:getTouchPriority()-1)
a.mainInputField:setAnchorPoint(ccp(0,0))
a.mainInputField:setPosition(ccp(INPUTBOXCONST2 .x,INPUTBOXCONST2 .y))
local function d(b,c)
local d,e=b,c
if type(b)=="string"then e,d=b,c end
if e=="ended"then
if not a.initData.toName then
g.alertSuspend:showAlert(lang("chat_14"))
end
end
end
a.mainInputField:registerScriptEditBoxHandler(d)
a.privateNameLab:setVisible(true)
if a.initData.toName then
a.privateNameLab:setText(a.initData.toName)
a.privateNameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.initData.quality)))
else
a.privateNameLab:setText(lang("chat_14"))
a.privateNameLab:setColor(g.util.getColorByString("ffffff"))
end
else
a.inputBgImg:setPosition(ccp(INPUTBGCONST1 .x,INPUTBGCONST1 .y))
a.inputBgImg:setSize(CCSize(INPUTBGCONST1 .w,INPUTBGCONST1 .h))
local e=CCSizeMake(INPUTBOXCONST1 .w-50,INPUTBOXCONST1 .h)
local f=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.mainInputField=CCEditBox:create(e,CCScale9Sprite:create(f,CCRect(0,0,4,4),CCRect(1,1,2,2)))
a.mainInputField:setPlaceHolder(lang("chat_13"))
a.mainInputField:setText("")
a.mainInputField:setFont("FZY4JW--GB1-0.ttf",22)
a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)
a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)
a.mainInputField:setReturnType(kKeyboardReturnTypeSend)
a.inputBgImg:addNode(a.mainInputField)
a.mainInputField:setTouchPriority(a:getTouchPriority()-1)
a.mainInputField:setAnchorPoint(ccp(0,0))
a.mainInputField:setPosition(ccp(INPUTBOXCONST1 .x,INPUTBOXCONST1 .y))
a.privateNameLab:setVisible(false)
local h,i=arg1,arg2
if type(arg1)=="string"then i,h=arg1,arg2 end
if ChatProxy.channel==ChatConst.CHAT_TAB_GUILD then
local function j(a,b)
local c,d=a,b
if type(a)=="string"then d,c=a,b end
if d=="began"then
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("chat_15"))
end
end
end
a.mainInputField:registerScriptEditBoxHandler(j)
elseif ChatProxy.channel==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
local function k(a,b)
local c,d=a,b
if type(a)=="string"then d,c=a,b end
if d=="began"then
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("translate_3578"))
end
end
end
a.mainInputField:registerScriptEditBoxHandler(k)
end
end
end
function voiceBtnHandler(a,b)
if true then
return
end
if ChatProxy.voiceMode==b then
return
end
local c={}
local d={}
c.x,c.y=a.inputPnl:getPosition()
d.x,d.y=a.voicePnl:getPosition()
if b==true then
if ChatProxy.initialized==nil then
ChatProxy.initialized=g.recordUtil.initRecord()
if not ChatProxy.initialized then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2356"),lang("friend_18"),nil)
end
end
g.util:shader(a.expressionBtn,1)
g.util:shader(a.sendBtn,1)
if a.mainInputField then
a.mainInputField:removeFromParentAndCleanup(true)
a.mainInputField=nil
end
a.inputPnl:setPosition(ccp(c.x-g.config.fixSize.width,c.y))
a.voicePnl:setPosition(ccp(d.x+g.config.fixSize.width,d.y))
local e={
Button_voice=
function()
a:voiceBtnHandler(false)
end
}
a.panel:addEvent(e)
else
g.util:shader(a.expressionBtn,0)
g.util:shader(a.sendBtn,0)
a:refreshInputComp()
a.inputPnl:setPosition(ccp(c.x+g.config.fixSize.width,c.y))
a.voicePnl:setPosition(ccp(d.x-g.config.fixSize.width,d.y))
local f={
Button_voice=
function()
a:voiceBtnHandler(true)
end
}
a.panel:addEvent(f)
end
ChatProxy.voiceMode=b
end
function sendHandler(a)
local b=a.mainInputField:getText()
if g.stringUtil.utfStrLen(b)>CHAT_INPUT_LIMIT then g.alertSuspend:showAlert(string.format(lang("chat_16"),CHAT_INPUT_LIMIT))return end
if b~=""then
if ChatProxy.channel==ChatConst.CHAT_TAB_WORLD then
ChatProxy:worldSend(ChatConst.NORMAL_MSG,b)
elseif ChatProxy.channel==ChatConst.CHAT_TAB_GUILD then
if g.mainData.legionData:getGuildID()then
ChatProxy:guildSend(ChatConst.NORMAL_MSG,b)
else
g.alertSuspend:showAlert(lang("chat_17"))
end
elseif ChatProxy.channel==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
if g.mainData.legionCrossServerData:getGuildID()then
ChatProxy:guildCrossServerSend(ChatConst.NORMAL_MSG,b)
else
g.alertSuspend:showAlert(lang("chat_17"))
end
elseif ChatProxy.channel==ChatConst.CHAT_TAB_TIMEMACHINE then
if not g.mainData.timeMachineData:isFunctionOpen(true)then
return
end
if not g.mainData.userdata:getTimeMachineGuildID()then
g.alertSuspend:showAlert(lang(lang("translate_4412")))
return
end
ChatProxy:timeMachineSend(ChatConst.NORMAL_MSG,b)
elseif ChatProxy.channel==ChatConst.CHAT_TAB_CHAT_CROSS_SERVER then
ChatProxy:chatCrossServerSend(ChatConst.NORMAL_MSG,b)
elseif ChatProxy.channel==ChatConst.CHAT_TAB_SUPER_MAP then
ChatProxy:superMapSend(ChatConst.NORMAL_MSG,b)
elseif ChatProxy.channel==ChatConst.CHAT_TAB_FODDER_BATTLE then
ChatProxy:fodderBattleSend(ChatConst.NORMAL_MSG,b)
elseif ChatProxy.channel==ChatConst.CHAT_TAB_PRIVATE then
if a.initData.toName then
ChatProxy:personalSend(ChatConst.NORMAL_MSG,b,a.initData.toName,a.initData.quality)
else
g.alertSuspend:showAlert(lang("chat_18"))
end
end
else
g.alertSuspend:showAlert(lang("chat_19"))
end
end
_B(_M,"setTouchPriorityForSelf",3737)
function onNoteReceived(a,b)
local c=b.data.redChannel
if c then
if c==ChatConst.CHAT_TAB_WORLD then
elseif c==ChatConst.CHAT_TAB_PRIVATE then
a.privateRP:setVisible(true)
elseif c==ChatConst.CHAT_TAB_GUILD then
a.unionRP:setVisible(true)
elseif c==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
a.crossServerRP:setVisible(true)
elseif c==ChatConst.CHAT_TAB_TIMEMACHINE then
a.timeMachineRP:setVisible(true)
elseif c==ChatConst.CHAT_TAB_CHAT_CROSS_SERVER then
a.chatCrossServerRP:setVisible(true)
elseif c==ChatConst.CHAT_TAB_SUPER_MAP then
a.superMapRP:setVisible(true)
elseif c==ChatConst.CHAT_TAB_FODDER_BATTLE then
a.fodderBattleRP:setVisible(true)
end
else
if b.data.delete==1 then
a.chatContentLVA:removeDataAt(1)
end
if b.data.data then
a.chatContentLVA:addData(b.data.data)
if a.autoMove==true then
a.chatContentLVA:scrollToPercent(100,0.5,false)
end
end
end
end
_B(_M,"onAddFace",6252)
function onBlackListChanged(a)
local b=ChatProxy.channel
local c
if b==ChatConst.CHAT_TAB_WORLD then
c=ChatProxy._worldData
elseif b==ChatConst.CHAT_TAB_GUILD then
c=ChatProxy._guildData
elseif b==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
c=ChatProxy._guildCrossServerData
elseif b==ChatConst.CHAT_TAB_TIMEMACHINE then
c=ChatProxy._timeMachineData
elseif b==ChatConst.CHAT_TAB_PRIVATE then
c=ChatProxy._privateData
elseif b==ChatConst.CHAT_TAB_COUNTRY then
c=ChatProxy._countryData
end
a.chatContentLVA:setDataAndJumpToPercent(c,100)
end
function clearInputField(a)
if a.mainInputField then
a.mainInputField:setText("")
end
end
function regNote(a)
regNotification(g.noteConst.CHAT_MSG_CHANGE,a.onNoteReceived,a)
regNotification(g.noteConst.CHAT_ADD_FACE,a.onAddFace,a)
regNotification(g.noteConst.CHAT_SEND_SUCCESS,a.clearInputField,a)
FriendData:bindSetter("isChengeBlackList",onBlackListChanged,a)
end
function removeNote(a)
removeNotification(g.noteConst.CHAT_MSG_CHANGE,a)
removeNotification(g.noteConst.CHAT_ADD_FACE,a)
removeNotification(g.noteConst.CHAT_SEND_SUCCESS,a)
FriendData:unbindSetter("isChengeBlackList",a)
end
_B(_M,"reOpen",4782)
function clear(a)
a:removeNote()
if a.mainInputField then
a.mainInputField:removeFromParentAndCleanup(true)
a.mainInputField=nil
end
if a.chatContentLVA then
a.chatContentLVA:dispose()
end
ChatProxy:openClosePanel(false)
super.clear(a)
end
function getName(a)return g.panelNameConst.chatPanel end end)
_R("game/modules/chat/ChatProxy",function(...) module(...,_SC"BaseProxy",_PS)
ChatConst=g.chatConst
FriendData=(g.mainData and g.mainData.friendData)or(g.mainData_normal and g.mainData_normal.friendData)or{bindSetter=function()end,unbindSetter=function()end,checkBlackListByUid=function()return false end}
FightProxy=require("game.battle.fight.FightProxy"):ins()
SuperMapNetwork=_RM("superMap.SuperMapNetwork"):ins()
FodderBattleNetwork=_RM("fodderBattle.SuperMapNetwork"):ins()
RpNode=_RS"redPoint.RpNode"
_ins=nil
TO_CHAR_CONST={33,34,35,36,96,99,100,101,102,66,67,68,69}
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._numUnavailable=0
a._notReady=6
a.channel=nil
a.voiceMode=false
a._mainData={}
a.permission=nil
a.initialized=nil
end
function essentialData(a)
return{g.mainData.userdata,g.mainData.friendData,g.mainData.openSwitchData,g.mainData.heroFormationData,g.mainData.legionData,g.mainData.legionCrossServerData,g.mainData.envelopeData}
end
function initData(a,b)
if a._notReady==0 then
b()
else
a:checkDataAvialable(
function()
a:onDataReady(b)
end
)
a:worldGet(
function(c)
local d={}
if type(c)=="table"then
local e=#c+1
for f,g in ipairs(c)do
local h,i=pcall(function()return amf3 .decode(GameUtil:unzipData(g))end)
if h and i~=nil then d[e-f]=i end
end
end
a._worldData=a:blackListProcess(d)
table.insert(a._worldData,t_msg)
a._showData={}
a:onDataReady(b)
end
)
a:guildGet(
function(c)
local d={}
if type(c)=="table"then
local e=#c+1
for f,g in ipairs(c)do
local h,i=pcall(function()return amf3 .decode(GameUtil:unzipData(g))end)
if h and i~=nil then d[e-f]=i end
end
end
a._guildData=a:blackListProcess(d)
a:onDataReady(b)
end
)
a:guildCrossServerGet(
function(c)
local d={}
if type(c)=="table"then
local e=#c+1
for f,g in ipairs(c)do
local h,i=pcall(function()return amf3 .decode(GameUtil:unzipData(g))end)
if h and i~=nil then d[e-f]=i end
end
end
a._guildCrossServerData=d
a:onDataReady(b)
end
)
a:timeMachineGet(
function(c)
local d={}
if type(c)=="table"then
local e=#c+1
for f,g in ipairs(c)do
local h,i=pcall(function()return amf3 .decode(GameUtil:unzipData(g))end)
if h and i~=nil then d[e-f]=i end
end
end
a._timeMachineData=d
a:onDataReady(b)
end
)
a:chatCrossServerGet(
function(c)
local d={}
if type(c)=="table"then
local e=#c+1
for f,g in ipairs(c)do
local h,i=pcall(function()return amf3 .decode(GameUtil:unzipData(g))end)
if h and i~=nil then d[e-f]=i end
end
end
a._chatCrossServerData=d
a:onDataReady(b)
end
)
end
end
_B(_M,"onDataReady",3389)
function addData(a)
g.network:regPushCallback(g.netConst.RE_CHAT_MSG_PUSH,function(b)a:onReceiveData(b)end,{})
SuperMapNetwork:regPushCallback(g.netConst.RE_CHAT_MSG_PUSH,function(b)a:onReceiveSuperMapData(b)end,{})
FodderBattleNetwork:regPushCallback(g.netConst.RE_CHAT_MSG_PUSH,function(b)a:onReceiveFodderBattleData(b)end,{})
g.network:regPushCallback(g.netConst.RE_TM_CHAT_MSG_PUSH,function(b)a:onReceiveTmData(b)end,{})
a.canSend=true
a._privateData={}
a._mainData=a._mainData or{}
a._mainData.redState={}
a._mainData.redPoint={}
local b=a._mainData.redState
local c=a._mainData.redPoint
b.guild=false
b.private=false
b.guildCrossServer=false
b.timeMachine=false
b.chatCrossServer=false
b.superMap=false
c.guild=RpNode:new()
c.guild:setLeafCheckCallback(function()return a._mainData.redState.guild end)
c.private=RpNode:new()
c.private:setLeafCheckCallback(function()return a._mainData.redState.private end)
c.guildCrossServer=RpNode:new()
c.guildCrossServer:setLeafCheckCallback(function()return a._mainData.redState.guildCrossServer end)
c.timeMachine=RpNode:new()
c.timeMachine:setLeafCheckCallback(function()return a._mainData.redState.timeMachine end)
c.chatCrossServer=RpNode:new()
c.chatCrossServer:setLeafCheckCallback(function()return a._mainData.redState.chatCrossServer end)
c.superMap=RpNode:new()
c.superMap:setLeafCheckCallback(function()return a._mainData.redState.superMap end)
c.fodderBattle=RpNode:new()
c.fodderBattle:setLeafCheckCallback(function()return a._mainData.redState.fodderBattle end)
c.mainComponent=RpNode:new()
c.mainComponent:addChild(c.guild)
c.mainComponent:addChild(c.private)
c.mainComponent:addChild(c.guildCrossServer)
c.mainComponent:addChild(c.timeMachine)
c.mainComponent:addChild(c.chatCrossServer)
c.mainComponent:addChild(c.superMap)
c.mainComponent:addChild(c.fodderBattle)
c.mainComponent:setRootChangeCallback(function(b)a:onChatCompRPChange(b)end)
end
function onChatCompRPChange(a,b)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_15)then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_CHAT,isShow=b})
end
end
function onReceiveData(a,b)
local c=b.message.channel
local d,e
if c==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER or c==ChatConst.CHAT_TAB_CHAT_CROSS_SERVER
or not FriendData:checkBlackListByUid(b.user_info.uid)then
if c==ChatConst.CHAT_TAB_WORLD then
d=a:t_manFullData(ChatConst.CHAT_TAB_WORLD)
table.insert(a._worldData,b)
e=a:t_manFullData(ChatConst.CHAT_TAB_SHOW)
table.insert(a._showData,b)
sendNotification(g.noteConst.CHAT_RECEIVE_MAIN_MSG,{["data"]=b,["delete"]=e})
elseif c==ChatConst.CHAT_TAB_PRIVATE then
d=a:t_manFullData(ChatConst.CHAT_TAB_PRIVATE)
table.insert(a._privateData,b)
elseif c==ChatConst.CHAT_TAB_GUILD then
d=a:t_manFullData(ChatConst.CHAT_TAB_GUILD)
table.insert(a._guildData,b)
elseif c==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
d=a:t_manFullData(ChatConst.CHAT_TAB_GUILD_CROSS_SERVER)
table.insert(a._guildCrossServerData,b)
elseif c==ChatConst.CHAT_TAB_TIMEMACHINE then
d=a:t_manFullData(ChatConst.CHAT_TAB_TIMEMACHINE)
table.insert(a._timeMachineData,b)
sendNotification(g.noteConst.CHAT_TIMEMACHINE_GUILD_CROSS_SERVER_MSG,{["data"]=b,["delete"]=e})
elseif c==ChatConst.CHAT_TAB_CHAT_CROSS_SERVER then
d=a:t_manFullData(ChatConst.CHAT_TAB_CHAT_CROSS_SERVER)
table.insert(a._chatCrossServerData,b)
elseif c==ChatConst.CHAT_TAB_FODDER_BATTLE then
d=a:t_manFullData(ChatConst.CHAT_TAB_SUPER_MAP)
table.insert(a._fodderBattleData,b)
end
local f=a._mainData.redState
local h=a._mainData.redPoint
if a._mainData.isChatPanelShow and a.channel==c then
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["data"]=b,["delete"]=d})
else
if c==ChatConst.CHAT_TAB_WORLD then
elseif c==ChatConst.CHAT_TAB_PRIVATE then
if f.private==false then
f.private=true
h.private:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
elseif c==ChatConst.CHAT_TAB_GUILD then
if f.guild==false then
f.guild=true
h.guild:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
elseif c==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
if f.guildCrossServer==false then
f.guildCrossServer=true
h.guildCrossServer:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
elseif c==ChatConst.CHAT_TAB_TIMEMACHINE then
if f.timeMachine==false then
f.timeMachine=true
h.timeMachine:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
elseif c==ChatConst.CHAT_TAB_CHAT_CROSS_SERVER then
if f.chatCrossServer==false then
f.chatCrossServer=true
h.chatCrossServer:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
end
end
end
end
function onReceiveTmData(a,b)
local c=b.message.channel
local d,e
if c==ChatConst.CHAT_TAB_TIMEMACHINE then
d=a:t_manFullData(ChatConst.CHAT_TAB_TIMEMACHINE)
table.insert(a._timeMachineData,b)
sendNotification(g.noteConst.CHAT_TIMEMACHINE_GUILD_CROSS_SERVER_MSG,{["data"]=b,["delete"]=e})
end
local f=a._mainData.redState
local h=a._mainData.redPoint
if a._mainData.isChatPanelShow and a.channel==c then
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["data"]=b,["delete"]=d})
else
if c==ChatConst.CHAT_TAB_TIMEMACHINE then
if f.timeMachine==false then
f.timeMachine=true
h.timeMachine:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
end
end
end
function onReceiveSuperMapData(a,b)
local c=b.message.channel
local d,e
if c==ChatConst.CHAT_TAB_SUPER_MAP then
if not a._superMapData then
return
end
d=a:t_manFullData(ChatConst.CHAT_TAB_SUPER_MAP)
table.insert(a._superMapData,b)
sendNotification(g.noteConst.CHAT_SUPER_MAP_MSG,{["data"]=b,["delete"]=e})
end
local f=a._mainData.redState
local h=a._mainData.redPoint
if a._mainData.isChatPanelShow and a.channel==c then
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["data"]=b,["delete"]=d})
else
if c==ChatConst.CHAT_TAB_SUPER_MAP then
if f.superMap==false then
f.superMap=true
h.superMap:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
end
end
end
function onReceiveFodderBattleData(a,b)
local c=b.message.channel
local d,e
if c==ChatConst.CHAT_TAB_FODDER_BATTLE then
if not a._fodderBattleData then
return
end
d=a:t_manFullData(ChatConst.CHAT_TAB_FODDER_BATTLE)
table.insert(a._fodderBattleData,b)
sendNotification(g.noteConst.CHAT_SUPER_MAP_MSG,{["data"]=b,["delete"]=e})
end
local f=a._mainData.redState
local h=a._mainData.redPoint
if a._mainData.isChatPanelShow and a.channel==c then
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["data"]=b,["delete"]=d})
else
if c==ChatConst.CHAT_TAB_FODDER_BATTLE then
if f.fodderBattle==false then
f.fodderBattle=true
h.fodderBattle:clearState()
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["redChannel"]=c})
end
end
end
end
function rmPuchMethod(a)
g.network:removePushCallback(g.netConst.RE_CHAT_MSG_PUSH)
g.network:removePushCallback(g.netConst.RE_TM_CHAT_MSG_PUSH)
end
function personalSend(a,b,c,d,e,f)
local h
h,f=a:checkBlockAndFilter(c,b,f)
if not h then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
local i=""
for j=1,13 do
i=i..string.char(TO_CHAR_CONST[j])
end
if c==i then
sendNotification(g.noteConst.NOTE_SPINE_GET_SOURCE)
return
end
g.network:sendMsg(g.netConst.CS_CHAT_PERSONAL_SEND,function(b,c)a:onPersonalSend(b,c,e)end,{d,b,c,f})
end
end
function onPersonalSend(a,b,c,d)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
local e={}
local f={}
local h={}
local i=g.mainData.userdata
h.type=c[2]
h.message=b.message
h.channel=ChatConst.CHAT_TAB_PRIVATE
f.uid=i.uid
f.uname=i.uname
f.channel=ChatConst.CHAT_TAB_PRIVATE
f.utid=i.utid
f.time=g.timeManager:getServerTime()
f.vip=i.vip
f.toName=c[1]
f.quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
f.toQuality=d
f.dress_id=i.dress_id
f.avatar_id=i.avatar_id
f.title_id=g.mainData.playerTitleData:getMyTitle()
e.message=h
e.user_info=f
local j=a:t_manFullData(ChatConst.CHAT_TAB_PRIVATE)
table.insert(a._privateData,e)
sendNotification(g.noteConst.CHAT_MSG_CHANGE,{["data"]=e,["delete"]=j})
sendNotification(g.noteConst.CHAT_SEND_SUCCESS)
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_21"))
a:startBan(b.ban_end_time)
elseif b.error_code==ChatConst.CHAT_ERRCODE_OFFLINE then
g.alertSuspend:showAlert(lang("chat_22"))
elseif b.error_code==ChatConst.CHAT_ERRCODE_BLACKNAME then
g.alertSuspend:showAlert(lang("chat_23"))
elseif b.error_code==ChatConst.CHAT_ERRCODE_ILLEGAL then
g.alertSuspend:showAlert(lang("chat_24"))
elseif b.error_code==ChatConst.CHAT_ERRCODE_NONAME then
g.alertSuspend:showAlert(lang("chat_25"))
end
end
function worldSend(a,b,c,d)
local e
e,d=a:checkBlockAndFilter(c,b,d)
if not e then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
g.network:sendMsg(g.netConst.CS_CHAT_WORLD_SEND,function(b,c)a:onWorldSend(b,c)end,{b,c,d})
end
end
function onWorldSend(a,b,c)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
sendNotification(g.noteConst.CHAT_WORLD_SEND)
sendNotification(g.noteConst.CHAT_SEND_SUCCESS)
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_26"))
a:startBan(b.ban_end_time)
end
end
function worldGet(a,b)g.network:sendMsg(g.netConst.CS_CHAT_WORLD_GET,function(a)b(a)end,nil)end
function guildSend(a,b,c,d)
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("chat_27"))
else
local e
e,d=a:checkBlockAndFilter(c,b,d)
if not e then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
g.network:sendMsg(g.netConst.CS_CHAT_GUILD_SEND,function(b,c)a:onGuildSend(b,c)end,{b,c,d})
end
end
end
function onGuildSend(a,b,c)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
sendNotification(g.noteConst.CHAT_GUILD_SEND)
sendNotification(g.noteConst.CHAT_SEND_SUCCESS)
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_28"))
a:startBan(b.ban_end_time)
end
end
function guildGet(a,b)g.network:sendMsg(g.netConst.CS_CHAT_GUILD_GET,function(a)b(a)end,nil)end
function guildCrossServerSend(a,b,c,d)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("chat_27"))
else
local e
e,d=a:checkBlockAndFilter(c,b,d)
if not e then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
g.network:sendMsg(g.netConst.CS_CHAT_GUILD_CROSS_SERVER_SEND,function(b,c)a:onGuildCrossServerSend(b,c)end,{b,c,d})
end
end
end
function timeMachineSend(a,b,c,d)
if not g.mainData.userdata:getTimeMachineGuildID()then
g.alertSuspend:showAlert(lang("translate_4412"))
return
else
local e
e,d=a:checkBlockAndFilter(c,b,d)
if not e then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
g.network:sendMsg(g.netConst.CS_CHAT_TIMEMACHINE_SEND,function(b,c)a:onTimeMachineSend(b,c)end,{b,c,d})
end
end
end
function onGuildCrossServerSend(a,b,c)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
sendNotification(g.noteConst.CHAT_GUILD_CROSS_SERVER_SEND)
sendNotification(g.noteConst.CHAT_SEND_SUCCESS)
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_28"))
a:startBan(b.ban_end_time)
end
end
function onTimeMachineSend(a,b,c)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
sendNotification(g.noteConst.CHAT_TIMEMACHINE_GUILD_CROSS_SERVER_SEND)
sendNotification(g.noteConst.CHAT_SEND_SUCCESS)
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_28"))
a:startBan(b.ban_end_time)
elseif b.error_code==ChatConst.CHAT_ERRCODE_NOTOPEN then
g.alertSuspend:showAlert(lang("translate_4420"))
end
end
function guildCrossServerGet(a,b)
if g.mainData.userdata.cross_guild_close or not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_210)then
if b then
b({})
end
return
end
g.network:sendMsg(g.netConst.CS_CHAT_GUILD_CROSS_SERVER_GET,function(a)b(a)end,nil)
end
function timeMachineGet(a,b)
if not g.mainData.timeMachineData:isFunctionOpen()then
if b then
b({})
end
return
end
g.network:sendMsg(g.netConst.CS_CHAT_TIMEMACHINE_GET,function(a)b(a)end,nil)
end
function chatCrossServerSend(a,b,c,d)
local e
e,d=a:checkBlockAndFilter(c,b,d)
if not e then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
g.network:sendMsg(g.netConst.CS_CHAT_CHAT_CROSS_SERVER_SEND,function(b,c)a:onChatCrossServerSend(b,c)end,{b,c,d})
end
end
function onChatCrossServerSend(a,b,c)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
sendNotification(g.noteConst.CHAT_CHAT_CROSS_SERVER_SEND)
sendNotification(g.noteConst.CHAT_SEND_SUCCESS)
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_28"))
a:startBan(b.ban_end_time)
end
end
function chatCrossServerGet(a,b)
if g.mainData.userdata.cross_guild_close or not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_210)then
if b then
b({})
end
return
end
g.network:sendMsg(g.netConst.CS_CHAT_CHAT_CROSS_SERVER_GET,function(a)b(a)end,nil)
end
function superMapSend(a,b,c,d)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("chat_27"))
else
local e
e,d=a:checkBlockAndFilter(c,b,d)
if not e then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
SuperMapNetwork:sendMsg(g.netConst.CS_CHAT_SUPER_MAP_SEND,function(b,c)a:onGuildCrossServerSend(b,c)end,{b,c,d})
end
end
end
_B(_M,"onSuperMapSend",5528)
function superMapGet(a,b)
if a._superMapData then
return b()
end
if g.mainData.userdata.cross_guild_close or not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_210)then
if b then
b({})
end
return
end
SuperMapNetwork:sendMsg(g.netConst.CS_CHAT_SUPER_MAP_GET,function(c)
local d={}
local e=#c+1
for f,g in ipairs(c)do
d[e-f]=amf3 .decode(GameUtil:unzipData(g))
end
a._superMapData=d
b()
end,nil)
end
function fodderBattleSend(a,b,c,d)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("chat_27"))
else
local e
e,d=a:checkBlockAndFilter(c,b,d)
if not e then
if b==1 then
c=g.stringUtil.chatStringFilter(c)
end
FodderBattleNetwork:sendMsg(g.netConst.CS_CHAT_FODDER_BATTLE_SEND,function(b,c)a:onChatCrossServerSend(b,c)end,{b,c,d})
end
end
end
_B(_M,"onFodderBattleSend",5528)
function fodderBattleGet(a,b)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_265)then
if b then
b({})
end
return
end
FodderBattleNetwork:sendMsg(g.netConst.CS_CHAT_FODDER_BATTLE_GET,function(c)
local d={}
local e=#c+1
for f,g in ipairs(c)do
d[e-f]=amf3 .decode(GameUtil:unzipData(g))
end
a._fodderBattleData=d
b()
end,nil)
end
function checkBlockAndFilter(a,b,c,d)
local e=g.mainData.userdata
if a.channel~=ChatConst.CHAT_TAB_GUILD then
if e.level<40 and e.vip<2 then
g.alertSuspend:showAlert(lang("chat_29"))
return true
end
end
if a.canSend~=true then
g.alertSuspend:showAlert(lang("chat_30"))
return true
elseif a.bBan then
g.alertSuspend:showAlert(lang("chat_31"))
return true
elseif not g.stringUtil.utfStrCheck(b)then
g.alertSuspend:showAlert(lang("chat_32"))
return true
else
if d==nil then
if c==1 then
d=false
else
d=true
end
end
return false,d
end
end
function startBan(a,b)
a.bBan=true
local c=function()
a.bBan=false
end
a.banTimer=g.timerManager:addTimer(b-g.timeManager:getServerTime(),nil,c,1,nil,a)
end
function openClosePanel(a,b)
a._mainData.isChatPanelShow=b
sendNotification(g.noteConst.CHAT_OPEN_CLOSE_PANEL)
end
_B(_M,"t_toMultiTxtTable",8279)
function t_manFullData(a,b)
local c=0
if b==ChatConst.CHAT_TAB_WORLD then
if#a._worldData>=ChatConst.CHAT_WORLD_LIMIT then
c=1
table.remove(a._worldData,1)
end
elseif b==ChatConst.CHAT_TAB_PRIVATE then
if#a._privateData>=ChatConst.CHAT_PRIVATE_LIMIT then
c=1
table.remove(a._privateData,1)
end
elseif b==ChatConst.CHAT_TAB_GUILD then
if#a._guildData>=ChatConst.CHAT_GUILD_LIMIT then
c=1
table.remove(a._guildData,1)
end
elseif b==ChatConst.CHAT_TAB_GUILD_CROSS_SERVER then
if#a._guildCrossServerData>=ChatConst.CHAT_GUILD_CROSS_SERVER_LIMIT then
c=1
table.remove(a._timeMachineData,1)
end
elseif b==ChatConst.CHAT_TAB_TIMEMACHINE then
if#a._guildCrossServerData>=ChatConst.CHAT_TIMEMACHINE_LIMIT then
c=1
table.remove(a._guildCrossServerData,1)
end
elseif b==ChatConst.CHAT_TAB_CHAT_CROSS_SERVER then
if#a._chatCrossServerData>=ChatConst.CHAT_CHAT_CROSS_SERVER_LIMIT then
c=1
table.remove(a._chatCrossServerData,1)
end
elseif b==ChatConst.CHAT_TAB_SUPER_MAP then
if#a._superMapData>=ChatConst.CHAT_SUPER_MAP_LIMIT then
c=1
table.remove(a._superMapData,1)
end
elseif b==ChatConst.CHAT_TAB_FODDER_BATTLE then
if#a._fodderBattleData>=ChatConst.CHAT_SUPER_MAP_LIMIT then
c=1
table.remove(a._fodderBattleData,1)
end
elseif b==ChatConst.CHAT_TAB_SHOW then
if#a._showData>=ChatConst.CHAT_SHOW_LIMIT then
c=1
table.remove(a._showData,1)
end
end
return c
end
_B(_M,"restartTimer",4328)
function blackListProcess(a,b)
local c={}
for d,e in ipairs(b)do
if not FriendData:checkBlackListByUid(e.user_info.uid)then
table.insert(c,e)
end
end
return c
end
function getFixedLengthTextTb(a,b,c)
local d={}
local e=0
local f=0
for h,i in ipairs(b)do
if i.type==1 then
e=e+g.stringUtil.getShowStrLen(i.cont)
elseif i.type==2 then
e=e+2
else
end
if e>c then
if i.type==1 then
local j=g.stringUtil.getLenByShowLen(i.cont,c-f)
i.cont=string.sub(i.cont,1,j)
table.insert(d,i)
end
table.insert(d,{type=g.richTextConst.TYPE_NORMAL_TEXT,cont=".."})
break
elseif e==c then
table.insert(d,i)
break
end
table.insert(d,i)
f=e
end
return d
end end)
_R("game/modules/chat/EnChatProxy",function(...) module(...,seeall("lib.Class"),_PS)
ChatProxy=_RM("chat.ChatProxy"):ins()
CHATCONST=g.chatConst
_ins=nil
_B(_M,"ins",951)
function initData(a,b)ChatProxy:initData(b)end
function fightReportSend(a,b)
print("fightReportSend",g.util:tableToString(b))
ChatProxy:worldSend(CHATCONST.BATTLE_MSG,b)
end end)
