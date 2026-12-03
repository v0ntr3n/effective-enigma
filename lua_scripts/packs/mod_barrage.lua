local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/barrage/BarrageHistoryCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BarrageProxy=_RM"barrage.BarrageProxy"
FriendProxy=_RM"friend.FriendProxy"
ChatUtil=require("utils.ChatUtil")
RichTextConst=g.richTextConst
function ctor(a,b)
super.ctor(a,b)
a.proxy=BarrageProxy:ins()
a.friendProxy=FriendProxy:ins()
a.char_limit=a.proxy.char_limit
a:setSize(CCSize(500,75))
a:initLayout()
end
function initLayout(a)a:addButton()end
function addButton(a)
local b=ImageView:create()
b:setAnchorPoint(CCPoint(0,0))
b:loadTexture("jsonUI/publicSource/word/public_word_jiahaoyou.png")
a:addChild(b)
a.image=b
local function c(b,c)
if c==TOUCH_EVENT_ENDED then
a:onButton()
end
end
b:addTouchEventListener(c)
b:setTouchEnabled(true)
end
function onButton(a)
if(a.ret["sender_uid"]==g.mainData.userdata.uid)then
return
end
a.friendProxy:requestFriend(a.ret["sender_uid"])
end
function isCanAddFriend(a)
if(a.ret["group_id"]~=g.mainData.userdata.group_id)then
return false
end
if(a.ret["sender_uid"]==g.mainData.userdata.uid)then
return false
end
if(g.mainData.friendData:checkFriendByUid(a.ret["sender_uid"]))then
return false
end
if(g.mainData.friendData:checkBlackListByUid(a.ret["sender_uid"]))then
return false
end
return true
end
function setData(a,b)
a.ret=b
a._canAddFriend=a:isCanAddFriend()
if(a.label)then
a.label:removeFromParentAndCleanup(true)
a.label=nil
end
a.label=a:creatRichLabel(b)
a.label:setPosition(ccp(75,0))
a:addChild(a.label)
local c=a.label:getSize()
local d,e=c.width,c.height
a.image:setPosition(ccp(75+d+5,0))
a.image:setVisible(a._canAddFriend)
end
function getRichText(a,b,c,d)
local e={}
local f=ChatUtil:t_toMultiTxtTable(b)
local h=ChatUtil:getFixedLengthTextTb(f,a.char_limit*2+30)
for i,j in ipairs(h)do
if j.type==1 then
local k={
type=RichTextConst.TYPE_ADV_TEXT,
text=j.cont
}
table.insert(e,k)
elseif j.type==2 then
local l={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(j.cont,26)
}
table.insert(e,l)
end
end
local m={fontSize=26,color=c,isStroke=true,StrokeColor=d,StrokeSize=1}
local n=g.richTextUtil:createRichTextFromTable(e,nil,m)
return n
end
function creatRichLabel(a,b)
local c=b["sender_uname"]
local d=b["sender_uid"]
local e=b["sender_utid"]
local f=b["server_id"]
local h=b["group_id"]
local i=b["dress_id"]
if(f~=g.mainData.userdata.server_id)then
c=string.format("%s.s%s",c,f%10000)
end
local j=nil
local k=nil
local l=g.mainData.legionData:getGuildID()
if(d==g.mainData.userdata.uid)then
j=ccc3(0x58,0xc1,0xf8)
k=ccc3(0x28,0x35,0x3d)
elseif(g.mainData.friendData:checkFriendByUid(d))then
j=ccc3(0x58,0xf2,0xd3)
k=ccc3(0x00,0x3d,0x41)
elseif(l and(l==b["guild_id"]))then
j=ccc3(0x58,0xf2,0xd3)
k=ccc3(0x00,0x3d,0x41)
else
j=ccc3(0xff,0xc8,0x5c)
k=ccc3(0x65,0x2d,0x09)
end
local m=a:getRichText(c,j,k)
m:setAnchorPoint(CCPoint(0,0))
local n=a:getRichText(":"..b["message"],j,k)
n:setAnchorPoint(CCPoint(0,0))
if(not a._canAddFriend)then
n:setPosition(ccp(m:getSize().width+10,0))
else
n:setPosition(ccp(m:getSize().width+100,0))
end
m:addChild(n)
if(e)then
local o=g.databaseManager.heroReader:getRowById(e)
local p=ImageView:create()
local q=nil
if(i)then
local r=g.databaseManager.fashionReader:getRowById(i)
q=string.format("%sbarrage/%s.png",g.resPathConst.Icon,r["barrage_head"][o["sex"]])
else
if(o["sex"]==1)then
q=string.format("%s%s.png",g.resPathConst.Icon,"barrage/barrage_1")
else
q=string.format("%s%s.png",g.resPathConst.Icon,"barrage/barrage_2")
end
end
p:loadTexture(q)
p:setScale(0.4)
p:setPosition(ccp(-30,28))
m:addChild(p)
end
return m
end end)
_R("game/modules/barrage/BarrageHistoryPanel",function(...) module(...,_SU"BasePanel",_PS)
BarrageProxy=_RM"barrage.BarrageProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BarrageHistoryCell=_RM"barrage.BarrageHistoryCell"
type=nil
TYPE_DEFAULT=0
TYPE_GUILDWAR=1
function ctor(a,b,c)
super.ctor(a)
if(c)then
a.type=c["type"]or TYPE_DEFAULT
else
a.type=TYPE_DEFAULT
end
a.proxy=BarrageProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_barrage_message")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_content"),nil,75,0,1,500)
a.listView:regCellCreater(a.cellCreater,a)
local b=nil
if(a.type==TYPE_GUILDWAR)then
b=a.proxy.msg_list_history_save_byRoomId[a.proxy.roomId_guildWar]or{}
else
b=a.proxy.msg_list_history_save
end
local c={}
for d,e in ipairs(b)do
table.insert(c,1,e)
end
a.listView:resetData(c)
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("BarrageHistoryCell")
if d==nil then
d=BarrageHistoryCell:new()
d:setCellType("BarrageHistoryCell")
end
return d
end
_B(_M,"createEventTable",2609)
function createTabSound(a)
local b={}
b["Button_close"]=3
return b
end
function getName(a)return g.panelNameConst.barrageHistoryPanel end end)
_R("game/modules/barrage/BarragePanel",function(...) module(...,_SU"BasePanel",_PS)
EditBox=_RU"EditBox"
BarrageProxy=_RM"barrage.BarrageProxy"
ChatFaceItem=_RM"chat.ChatFaceItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
maxLength=40
is_expression_visible=nil
function ctor(a,b,c)
super.ctor(a)
a.proxy=BarrageProxy:ins()
if(c)then
a.roomId=c["roomId"]
else
a.roomId=1
end
a:regNote()
a.proxy:getState(function()a:onDataReady()end)
end
_B(_M,"onDataReady",979,"dispose",993)
function regNote(a)regNotification(g.noteConst.CHAT_ADD_FACE,a.onAddFace,a)end
function removeNote(a)removeNotification(g.noteConst.CHAT_ADD_FACE,a)end
function onAddFace(a,b)
local c=b["data"]["faceId"]
local d=g.expressionConst.getNameById(c)
local e=a.inputBox:getText()
local f=string.format("%s#%s",e,d)
if(g.stringUtil.utfStrLen(f)>=a.proxy.char_limit)then
f=e
end
a.inputBox:setText(f)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_barrage_main")
a:addWidget(a.panel)
a.panel:getUIByName("Image_bg"):setTouchEnabled(true)
a.panel:getUIByName("Image_chat"):setTouchEnabled(true)
a.panel:getUIByName("Label_content"):setVisible(false)
a.panel:getUIByName("Button_send"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:getUIByName("Button_send"):setTitleOffsetPosition(ccp(0,2))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_head=a.panel:getUIByName("Image_head")
local b=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
local c=string.format("%sbarrage/%s.png",g.resPathConst.Icon,b["barrage_head"][g.mainData.userdata.sex])
a.image_head:loadTexture(c)
a:createInputBox()
a:initListView()
a.image_chat=a.panel:getUIByName("Image_chat")
a.is_expression_visible=false
a.image_chat:setVisible(a.is_expression_visible)
a.image_openBg=a.panel:getUIByName("Image_openBg")
a.image_openBg:setTouchEnabled(true)
a.image_open=a.panel:getUIByName("Image_open")
a:updateImageOpen()
end
function updateImageOpen(a,b)
local c=a.proxy.state or false
if(tolua.isnull(a.image_open))then return end
a.image_open:setVisible(not c)
end
function createInputBox(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(330,120),nil,true)
a.inputBox:setPosition(ccp(4,-1))
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("barrage_1"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(a.proxy.char_limit)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(a:getTouchPriority())
a.panel:getUIByName("Image_contentBg"):addNode(a.inputBox)
end
function initListView(a)
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_chat"),ChatFaceItem,48,2,12,48,2)
a.faceData={}
for b=1,28 do
a.faceData[b]=b
end
a.listView:resetData(a.faceData)
end
function createEventTable(a)
local b={}
b["Button_send"]=function()a:onButtonSend()end
b["Button_expression"]=function()a:onButtonExpression()end
b["Image_openBg"]=function()a:onOpen()end
b["Button_message"]=function()a:onBtnMsg()end
return b
end
function createTabSound(a)
local b={}
b["Button_send"]=2
b["Button_expression"]=2
b["Image_openBg"]=65
b["Button_message"]=2
return b
end
function onBtnMsg(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2234"),lang("friend_18"),nil)
return
end
g.moduleManager.open(g.panelNameConst.barrageHistoryPanel,{["type"]=a.type})
end
function onOpen(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2234"),lang("friend_18"),nil)
return
end
local b=a.roomId
local c=a.proxy.state or false
a.proxy:setState(not c,function()a:updateImageOpen()end,b)
end
function onButtonExpression(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2234"),lang("friend_18"),nil)
return
end
a.is_expression_visible=not a.is_expression_visible
a.image_chat:setVisible(a.is_expression_visible)
end
function onButtonSend(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2234"),lang("friend_18"),nil)
return
end
if(a.proxy.is_sending)then return end
local b=a.inputBox:getText()
if(b=="")then
g.alertSuspend:showAlert(lang("barrage_2"))
return
end
if not g.stringUtil.utfStrCheck(b)then
g.alertSuspend:showAlert(lang("barrage_3"))
return
end
local c=g.timeManager:getServerTime()
if(c-a.proxy.last_time<a.proxy.cd)then
g.alertSuspend:showAlert(lang("barrage_4"))
return
end
local d=function(b)a.proxy:sendBarrage(b)a:close()end
a.inputBox:setText("")
if(a.proxy.state==false)then
a.proxy:setState(true,function()a:updateImageOpen()d(b)end,a.roomId)
else
d(b)
end
end
_B(_M,"setTouchPriorityForSelf",3734)
function getName(a)return g.panelNameConst.barragePanel end end)
_R("game/modules/barrage/BarrageProxy",function(...) module(...,_SC"BaseProxy",_PS)
ChatUtil=require("utils.ChatUtil")
RichTextConst=g.richTextConst
_ins=nil
_B(_M,"ins",951)
state=nil
roomId=nil
is_sending=nil
cur_num=nil
channel_num=8
in_room=nil
msg_list=nil
msg_list_history=nil
delay_list={0.1,0.2,0.3,0.5,0.8,1.3,2.1,3.4}
msg_list_history_save=nil
msg_list_history_save_byRoomId=nil
getBarrageRecord_finish=nil
useBarrage2=nil
function ctor(a)
super.ctor(a)
a:regPushCallback()
a.char_limit=g.databaseManager.currentConfigReader:getConfig()["barrage_char_limit"]
a.cd=g.databaseManager.currentConfigReader:getConfig()["barrage_CD"]
a.msg_list={}
a.msg_list_history={}
a.msg_list_history_save={}
a.msg_list_history_save_byRoomId={}
a.cur_num=0
end
function regPushCallback(a)
local b=function(b)a:onMsg(b)end
g.network:regPushCallback("re.barrage.sendmessage",b)
end
function getBarrageRecord(a)
a.getBarrageRecord_finish=nil
a.msg_list_history_save={}
g.network:sendMsg("barrage.getBarrageRecord",
function(b,c)
a:onGetBarrageRecord(b,c)
end,
{a.roomId or 1})
end
function onGetBarrageRecord(a,b)
for c,d in pairs(b)do
table.insert(a.msg_list_history_save,d)
end
a.getBarrageRecord_finish=true
end
function onMsg(a,b)
if(a.in_room)then
if(#a.msg_list>=300)then return end
table.insert(a.msg_list,b)
a:processMsgList()
else
if(#a.msg_list_history>=300)then return end
table.insert(a.msg_list_history,b)
end
if(a.getBarrageRecord_finish)then
if(#a.msg_list_history_save>=50)then
table.remove(a.msg_list_history_save,1)
end
table.insert(a.msg_list_history_save,b)
end
end
_B(_M,"processMsgList",5644,"getMsg",5931,"initPool",6283)
function playLabel(a,b)
local c=a:creatRichLabel(b)
local d=g.config.fixSize.width+50
a.pool_index=a.pool_index+1
local e=a.pool_index%channel_num+1
local f=0.1*g.config.fixSize.height+60*a.pool[e]
c:setPosition(ccp(d,f))
local h=c:getSize()
local i,j=h.width,h.height
if(a.useBarrage2)then
g.layerManager.barrageLayer2:addChild(c)
else
g.layerManager.barrageLayer:addChild(c)
end
a.cur_num=a.cur_num+1
local k=CCArray:create()
k:addObject(CCDelayTime:create(delay_list[math.random(1,8)]))
k:addObject(CCMoveTo:create(10,ccp(-i,f)))
local l=function()
c:removeFromParentAndCleanup(true)
a.cur_num=a.cur_num-1
a:processMsgList()
end
k:addObject(CCCallFunc:create(l))
local m=CCSequence:create(k)
c:runAction(m)
end
_B(_M,"getRichText",7725,"creatRichLabel",8371)
function sendLocalBarrage(a,b)
local c={}
c["message"]=b
c["sender_uid"]=g.mainData.userdata.uid
c["sender_uname"]=g.mainData.userdata.uname
c["sender_utid"]=g.mainData.userdata.utid
c["server_id"]=g.mainData.userdata.server_id
a:onMsg(c)
end
function sendBarrage(a,b,c)
if(a.roomId==nil)then
return
end
a.is_sending=true
local d=a.roomId
g.network:sendMsg("barrage.sendBarrage",
function(b,d)
a:onSendBarrage(b,d,c)
end,
{d,b})
end
function onSendBarrage(a,b,c,d)
a.is_sending=nil
if(b==true)then
local e=g.timeManager:getServerTime()
a.last_time=e
if(d)then d()end
else
g.alertSuspend:showAlert(lang("barrage_4"))
end
end
function getState(a,b)
g.network:sendMsg("barrage.get",
function(c,d)
a:onGetState(c,d,b)
end,
{})
end
function onGetState(a,b,c,d)
a.state=b["is_open"]
a.last_time=b["send_time"]
if(d)then d()end
end
function setState(a,b,c,d)
g.network:sendMsg("barrage.set",
function(d,e)
a:onSetState(d,e,b,c)
end,
{b,d})
end
function onSetState(a,b,c,d,e)
if(b==true)then
a.state=d
if(a.state==false)then
a:clearBarrage()
end
if(e)then e()end
end
end
function enterRoom(a,b,c,d)
a.useBarrage2=d or false
a:showBarrageLayer(true)
g.network:sendMsg("barrage.enterRoom",
function(b,d)
a:onEnterRoom(b,d,c)
end,
{b})
end
function onEnterRoom(a,b,c,d)
a.in_room=true
a.roomId=c[1]
a.is_sending=nil
a.cur_num=0
a:initPool()
if(d)then d()end
a:processMsgList()
a:getBarrageRecord()
end
function leaveRoom(a,b)
a.useBarrage2=false
a:showBarrageLayer(false)
a.in_room=nil
a:clearBarrage()
if(b)then b()end
end
function onLeaveRoom(a,b,c,d)
a.roomId=nil
a:clearBarrage()
if(d)then d()end
end
function showBarrageLayer(a,b)
g.layerManager.barrageLayer:setVisible(b)
g.layerManager.barrageLayer2:setVisible(b)
end
function clearBarrage(a)
a.cur_num=0
g.layerManager.barrageLayer:removeAllChildrenWithCleanup(true)
g.layerManager.barrageLayer2:removeAllChildrenWithCleanup(true)
end
function enterGuildWarRoom(a,b,c)
a.roomId_guildWar=b
a.in_room=true
a.is_sending=nil
a:initPool()
a:showBarrageLayer(true)
a:getGWBarrageRecord(a.roomId_guildWar,c)
end
function sendGuildWarBarrage(a,b,c)
a.is_sending=true
local d=a.roomId_guildWar
g.network:sendMsg("barrage.sendGuildWarBarrage",
function(b,d)
a:onSendBarrage(b,d,c)
end,
{d,b})
end
function getGWBarrageRecord(a,b,c)
g.network:sendMsg("barrage.getGWBarrageRecord",
function(d,e)
a:onGetGWBarrageRecord(d,e,b,c)
end,
{b})
end
function onGetGWBarrageRecord(a,b,c,d,e)
local f={}
for g,h in pairs(b)do
table.insert(f,h)
table.insert(a.msg_list_history,h)
end
a.msg_list_history_save_byRoomId[d]=f
if(e)then e()end
a:processMsgList()
end end)
_R("game/modules/barrage/MainTownBarrageProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)ChatUtil=require("utils.ChatUtil")RichTextConst=g.richTextConst
_ins=nil function ins(self)_ins=_ins or self:new()return _ins end state=nil is_sending=nil cur_num=nil
channel_num=8 in_room=nil msg_list=nil msg_list_history=nil delay_list={0.1,0.2,0.3,0.5,0.8,1.3,2.1,3.4}
function ctor(self)super.ctor(self)self:regPushCallback()self.char_limit=g.databaseManager.currentConfigReader:getConfig()["barrage_char_limit"]
self.msg_list={}self.msg_list_history={}self.cur_num=0 end
function regPushCallback(self)local fun=function(ret)self:onMsg(ret)end g.network:regPushCallback("re.maincity.sendmessage",fun)
end function onMsg(self,ret)if(self.in_room)then if(#self.msg_list>=300)then return end table.insert(self.msg_list,ret)
self:processMsgList()else if(#self.msg_list_history>=300)then return end table.insert(self.msg_list_history,ret)
end end function processMsgList(self)if(self.state==false)then return end if(self.cur_num>=channel_num)then
return end local num_sub=channel_num-self.cur_num for i=1,num_sub do local msg=self:getMsg()if(msg)then
self:playLabel(msg)end end end
function getMsg(self)if(#self.msg_list>0)then local msg=self.msg_list[1]table.remove(self.msg_list,1)
return msg end if(#self.msg_list_history>0)then local msg=self.msg_list_history[1]table.remove(self.msg_list_history,1)
return msg end end function initPool(self)local t={}for i=1,channel_num do t[i]=i end self.pool={}self.pool_index=1
while(#t>0)do local index=math.random(1,#t)table.insert(self.pool,t[index])table.remove(t,index)end end
function playLabel(self,ret)local label=self:creatRichLabel(ret)local x=g.config.fixSize.width+50 self.pool_index=self.pool_index+1
local pool_index=self.pool_index%channel_num+1 local y=0.1*g.config.fixSize.height+60*self.pool[pool_index]
label:setPosition(ccp(x,y))local size=label:getSize()local w,h=size.width,size.height g.layerManager.barrageLayer3:addChild(label)
self.cur_num=self.cur_num+1 local arr=CCArray:create()arr:addObject(CCDelayTime:create(delay_list[math.random(1,8)]))
arr:addObject(CCMoveTo:create(10,ccp(-w,y)))local callback=function()label:removeFromParentAndCleanup(true)
self.cur_num=self.cur_num-1 self:processMsgList()end arr:addObject(CCCallFunc:create(callback))local sep=CCSequence:create(arr)
label:runAction(sep)end function getRichText(self,str,color,strokeColor)local textTb={}local tTb=ChatUtil:t_toMultiTxtTable(str)
local msgTable=ChatUtil:getFixedLengthTextTb(tTb,self.char_limit*2+30)for k,v in ipairs(msgTable)do if v.type==1 then
local t_textTb={type=RichTextConst.TYPE_ADV_TEXT,text=v.cont}table.insert(textTb,t_textTb)elseif v.type==2 then
local t_imgTb={type=RichTextConst.TYPE_CUSTOM,node=g.richTextUtil:createExpressionById(v.cont,26)}table.insert(textTb,t_imgTb)
end end local defTb={fontSize=26,color=color,isStroke=false,StrokeColor=strokeColor,StrokeSize=1}local richText=g.richTextUtil:createRichTextFromTable(textTb,nil,defTb)
return richText end function creatRichLabel(self,ret)local name=ret["sender_uname"]local uid=ret["sender_uid"]
local utid=ret["sender_utid"]local server_id=ret["server_id"]local group_id=ret["group_id"]local dress_id=ret["dress_id"]
local color=nil local strokeColor=nil local guild_id=g.mainData.legionData:getGuildID()if(uid==g.mainData.userdata.uid)then
color=ccc3(0x58,0xc1,0xf8)elseif(g.mainData.friendData:checkFriendByUid(uid))then color=ccc3(0x58,0xf2,0xd3)
elseif(guild_id and(guild_id==ret["guild_id"]))then color=ccc3(0x58,0xf2,0xd3)else color=ccc3(0xff,0xc8,0x5c)
end if(server_id~=g.mainData.userdata.server_id)then name=string.format("%s.s%s",name,server_id%10000)end
local label=self:getRichText(string.format("%s:%s",name,ret["message"]),color,strokeColor)label:setAnchorPoint(CCPoint(0,0))
if(utid)then local record=g.databaseManager.heroReader:getRowById(utid)local image=ImageView:create()
local path=nil if(dress_id)then local record_fashion=g.databaseManager.fashionReader:getRowById(dress_id)
path=string.format("%sbarrage/%s.png",g.resPathConst.Icon,record_fashion["barrage_head"][record["sex"]])
else if(record["sex"]==1)then path=string.format("%s%s.png",g.resPathConst.Icon,"barrage/barrage_1")else
path=string.format("%s%s.png",g.resPathConst.Icon,"barrage/barrage_2")end end image:loadTexture(path)
image:setScale(0.4)image:setPosition(ccp(-23,28))label:addChild(image)end local w,h=label:getSize().width,label:getSize().height
local image_bg=ImageView:create()image_bg:setAnchorPoint(CCPoint(0,0))image_bg:setPosition(CCPoint(-10,0))
image_bg:loadTexture("jsonUI/publicSource/bg/public_bg_barrage.png")image_bg:setScale9Enabled(true)
image_bg:setCapInsets(CCRect(73,6,2,2))image_bg:setSize(CCSize(w+20,h))label:addChild(image_bg,-1)return label
end function enterRoom(self,callback)self:showBarrageLayer(true)local done=false local function finishOnce(ret,args)
if done then return end done=true self:onEnterRoom(ret or{},args,callback)end local cbName=g.network:sendMsg("newYearGift.enter",finishOnce,{},true)
g.timerManager:addTimer(0.5,nil,function()if not done and(not cbName or not(g.network.mContext and g.network.mContext[cbName]))then
finishOnce({},{})end end,1,nil,nil,0)end
function onEnterRoom(self,ret,args,callback)self.in_room=true self.is_sending=nil self.cur_num=0 self:initPool()
if(callback)then callback()end self:processMsgList()end
function leaveRoom(self,callback)self:showBarrageLayer(false)g.network:sendMsg("newYearGift.leave",
function(ret,args)self:onLeaveRoom(ret,args,callback)end,{},true)end
function onLeaveRoom(self,ret,args,callback)self:clearBarrage()if(callback)then callback()end end
function getMainTownBarrageState(self)local endTime=g.mainData.configData:getConfig("actNewYearEndStamp")
if endTime==0 and g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEWYEAR)~=nil then endTime=g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEWYEAR).endTime
end local curTime=g.timeManager:getServerTime()self.state=endTime>curTime return self.state end
function setStateOffTime(self,state,callback)self.state=state if(self.state==false)then self:clearBarrage()
g.mainData.configData:setConfig("actNewYearEndStamp",1)else local endTime=g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEWYEAR).endTime
g.mainData.configData:setConfig("actNewYearEndStamp",endTime)end if(callback)then callback()end end
function showBarrageLayer(self,b)g.layerManager.barrageLayer3:setVisible(b)end
function clearBarrage(self)self.cur_num=0 g.layerManager.barrageLayer3:removeAllChildrenWithCleanup(true)
end
end end,true)
