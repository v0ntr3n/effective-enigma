local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/mail/MailPanel",function(...)module(...,_SU"BasePanel",_PS)TabButtonList=_RU
"TabButtonList"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"MailProxy=_RM"mail.MailProxy"MailItemUI=_RM
"mail.components.MailItemUI"curtabIndex=1 function ctor(a,b,c)super.ctor(a,b)a.proxy=MailProxy:ins()a.isShowBg=false if c and
type(c)=="table"then a.curtabIndex=c[1]a.isShowBg=c[2]else a.curtabIndex=c or g.mailConst.MAIL_BTN_ALL end a.proxy:
checkDataAvialable(function(...)a:initPanel()end)a:addNoter()end function addNoter(a)regNotification(g.noteConst.
MAIL_NEW_LOADED,a.newMailHandler,a)end function removeNoter(a)removeNotification(g.noteConst.MAIL_NEW_LOADED,a)end function
initPanel(a)g.stat.sendStat(g.pointConst.POINT_MAIL)a:setBlackBg()a.proxy:readAllMail()a.panel=g.baseJsonUI:new("UI_Mail")a:
addWidget(a.panel)a.uiMailList=a.panel:getUIByName("ListView_mail")a.image_mainBg=a.panel:getUIByName("Image_mainBg")a.
Label_title=a.panel:getUIByName("Label_title")a.image_mainBg:setVisible(a.isShowBg)g.util.addLabelStroke(a.Label_title,ccc3(
0x2d,0x1a,0x08))a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17
,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}local c={}local d=nil for e,f in ipairs(a.proxy.tablist)do local h
=a.panel:getUIByName(f)if e==a.curtabIndex then d=h end b[h]=function()a:tabClickHandler(e)end h:setTitleOffsetPosition(ccp(2
,5))c[h]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON end a.tabButtons:setButtons(b)a.tabButtons:setTouchBeginSoundMap(c)a.
tabButtons:setDefaultSelect(d)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.
listViewAdapter=a.listViewAdapter or ListViewWithBaseCellAdapter:new()a.listViewAdapter:regUI(a.uiMailList,MailItemUI,125,5,1
,740,0)a:refreshList()end function tabClickHandler(a,b)a.curtabIndex=b a:refreshList()end _B(_M,"createTabEvent",2748,
"createTabSound",1921)function refreshList(a)local b=a.proxy:getMailList(a.curtabIndex)a.listViewAdapter:resetData(b)a.
listViewAdapter:selectedIndex(1)a:_startMotion()end _B(_M,"_startMotion",4425,"newMailHandler",158,"rewardSuccess",158)
function dispose(a)a:removeNoter()a.listViewAdapter=nil a.proxy=nil end function getName(a)return g.panelNameConst.mailPanel
end end)_R("game/modules/mail/MailProxy",function(...)module(...,_SC"BaseProxy",_PS)tablist={"Button_all","Button_system",
"Button_battle","Button_intimate"}_B(_M,"ins",951)function ctor(a)a.mailMap={}super.ctor(a)end function getMailList(a,b)local
c=g.mainData.mailData if b==g.mailConst.MAIL_BTN_ALL then return c.list_all elseif b==g.mailConst.MAIL_BTN_PLAYER then return
c.list_player elseif b==g.mailConst.MAIL_BTN_SYSTEM then return c.list_sys elseif b==g.mailConst.MAIL_BTN_BATTLE then return
c.list_battle end end function getMailDetail(a,b)if a.mailMap[b]then sendNotification(g.noteConst.MAIL_CONTENT_LOADED,a.
mailMap[b])return end local c=function(c)a:mailDetailLoaded(c,b)end g.network:sendMsg(g.netConst.CS_GET_MAIL_DETAIL,c,{b})end
function mailDetailLoaded(a,b,c)local d=g.mainData.mailData local e=a:getMailTypeById(c)local f=MailContent:new(c,e,b)local h
=d:getMailElement(c)f:fillContent(h)a.mailMap[c]=f d:openMail(c,b.readTime or b.read_time)sendNotification(g.noteConst.MAIL_CONTENT_LOADED,f
)end function sendMail(a,b,c,d,e)local f=function(b,c)a:onSendMail(b,c,e)end g.network:sendMsg(g.netConst.CS_SEND_MAIL,f,{b,c
,d})end function onSendMail(a,b,c,d)if b=="ok"or(type(b)=="table"and b["ret"]=="ok")then if d then d()end end end function
readAllMail(a)local b=function(b,c)a:onReadAllMail(b,c)end g.network:sendMsg(g.netConst.CS_MAIL_READALLMAIL,b,nil,false)end
function onReadAllMail(a)g.mainData.mailData:setAllMailReadTime()end function getMailTypeById(a,b)return g.mainData.mailData:
getMailTypeById(b)end function essentialData(a)return{g.mainData.userdata,g.mainData.mailData}end end)_R(
"game/modules/mail/MailSendPanel",function(...)module(...,_SU"BasePanel",_PS)EditBox=_RU"EditBox"MailProxy=_RM
"mail.MailProxy"FriendProxy=_RM"friend.FriendProxy"function ctor(a,b,c) super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.name=c["name"]a.uid=c["uid"]a.quality=c["quality"]a.
proxy=MailProxy:ins()a.friendProxy=FriendProxy:ins()a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.
baseJsonUI:new("UI_MailPop")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.
image_content=a.panel:getUIByName("Image_content")a.label_send=a.panel:getUIByName("Label_send")a.label_sendName=a.panel:
getUIByName("Label_sendName")a.Button_send=a.panel:getUIByName("Button_send")a.Button_cancel=a.panel:getUIByName(
"Button_cancel")a.Button_send:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.Button_cancel:enableTitleStroke(ccc3(0x82,0x3d,
0x0f),1,true)if a.quality==nil or a.quality==0 then a.quality=1 end a.label_sendName:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a.quality)))a.label_sendName:setText(a.name)a:addWidget(a.panel)a:initInput()end function initInput(a)
local b=CCSizeMake(350,150)local c=CCSizeMake(b.width,b.height)local d=g.resPathConst.PublicSource..
"bg/public_bg_inputBg.png"a.inputBox=EditBox:new(c,nil,true)a.inputBox:setPlaceHolder(lang("mail_3"))a.inputBox:
setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)a.inputBox:setMaxLength(45)a.inputBox:
setAnchorPoint(CCPoint(0.5,0.5))a.inputBox:setPosition(ccp(572,395))a:addChild(a.inputBox)end function createTabEvent(a)local
b={}b["Button_send"]=function()if g.mainData.userdata.vip>=a.friendProxy.chatMailVIP or g.mainData.userdata.level>=a.
friendProxy.chatMailLV then a:send()else g.tipsManager:showAlertSuspend(a.friendProxy.chatMailTips)end end b["Button_cancel"]
=function()a:close()end return b end function createTabSound(a)local b={}b["Button_send"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function send(a)local b=a.inputBox:getText()local c=g.
stringUtil.utfStrLen(b)if b==nil or b==""then g.alertSuspend:showAlert(lang("mail_4"))elseif c>40 then g.alertSuspend:
showAlert(lang("mail_5"))else local d=function()g.alertSuspend:showAlert(lang("mail_6"))a:close()end a.proxy:sendMail(a.uid,
"",b,d)end end function getName(a)return g.panelNameConst.mailSendPanel end function dispose(a)a.friendProxy=nil a.panel=nil
a.proxy=nil super.dispose(a)end end)_R("game/modules/mail/components/MailItemUI",function()return function(...)module(...,
seeall("ui.BaseListViewCell"),package.seeall)MailProxy=require("game.modules.mail.MailProxy")FightProxy=require(
"game.battle.fight.FightProxy"):ins()function ctor(self)self.linkFuchouId={}self.linkFuchouId[60]=1 self.linkFuchouId[121]=2
self.proxy=MailProxy:ins()self.mineProxy=require("game.modules.mine.EnMineProxy"):ins()self.mineCsProxy=require(
"game.modules.mineCs.EnMineCsProxy"):ins()self:initLayout()super.ctor(self)end function initLayout(self)self.tmplate=g.
baseJsonUI:new("UI_MailContent")self.pl_sendName=self.tmplate:getUIByName("Panel_sendName")self.lb_title=self.tmplate:
getUIByName("Label_title")self.lb_date=self.tmplate:getUIByName("Label_date")self.btn_skip=self.tmplate:getUIByName(
"Button_skip")self.btn_fuchou=self.tmplate:getUIByName("Button_fuchou")self.btn_zhanbao=self.tmplate:getUIByName(
"Button_zhanbao")self.btn_huifu=self.tmplate:getUIByName("Button_huifu")self.lb_fromName=self.tmplate:getUIByName(
"Label_fromName")self.Image_mail_icon=self.tmplate:getUIByName("Image_mail_icon")self.Label_content=self.tmplate:getUIByName(
"Label_content")self.pl_vip=self.tmplate:getUIByName("Panel_vip")self.pl_vipNum=self.tmplate:getUIByName("Panel_vipNum")self.
vipImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)self.vipImg:setPosition(ccp(0,3))self.vipImg:setAnchorPoint(
CCPoint(0,0.5));self.vipImg:setScale(0.6)self.pl_vipNum:addChild(self.vipImg)self:addChild(self.tmplate)self.tmplate:
addEvent(self:createTabEvent())self.tmplate:addTouchBeginSoundMap(self:createTabSound())self:setSize(CCSize(490,95))end
function createTabEvent(self)local tab={}tab["Button_skip"]=function()self:clickHandler()end tab["Button_fuchou"]=function()
self:fuchouHandler()end tab["Button_zhanbao"]=function()self:zhanbaoHandler()end tab["Button_huifu"]=function()self:
clickHandler()end return tab end function createTabSound(self)local tab={}tab["Button_skip"]=g.soundConst.
SOUND_UI_NORMAL_CLICK tab["Button_fuchou"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_zhanbao"]=g.soundConst.
SOUND_UI_NORMAL_CLICK tab["Button_huifu"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function setData(self,data,index)
self.data=data self.brid=nil self.mail_type=data["mail_type"]self.mid=data["mid"]self.sender_uid=data["sender_uid"]self.
sender_uname=data["sender_uname"]self.va_extra=data["va_extra"]self.subject=data["subject"]self.template_id=data[
"template_id"]self.recv_time=data["recv_time"]self.content=data["content"]local cur=g.timeManager:getServerTime()self.lb_date
:setText(g.timeUtil:getFormatPassTime(cur-self.recv_time))self.pl_sendName:setVisible(g.mailConst.MAIL_PLAYER==self.mail_type
)if g.mailConst.MAIL_PLAYER==self.mail_type then self.pl_sendName:setVisible(g.mailConst.MAIL_PLAYER==self.mail_type)self.
Label_content:setText(self.content)self.lb_fromName:setText(self.sender_uname)local size=self.lb_fromName:getSize()local x=
self.lb_fromName:getPositionX()local posy=self.pl_vip:getPositionY()self.pl_vip:setPosition(ccp(x+size.width,posy))self.
lb_title:setText(lang("translate_342"))local iconTexturePath=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,
"public_icon_mail_friend")self.Image_mail_icon:loadTexture(iconTexturePath)self.btn_zhanbao:setVisible(false)self.btn_skip:
setVisible(false)self.btn_fuchou:setVisible(false)self.btn_huifu:setVisible(true)self.pl_vip:setVisible(true)self.vipImg:
setText(data["vip"]or 0)else self.btn_huifu:setVisible(false)self.pl_vip:setVisible(false)local tid=tonumber(self.template_id
)self.mailTepData=(tid and tid>0)and g.databaseManager.mailReader:getRowById(tid)or nil if self.mailTepData then local
iconName=(self.mailTepData["mail_icon"]and self.mailTepData["mail_icon"]~="")and self.mailTepData["mail_icon"]or
"public_icon_mail_alliance"local iconTexturePath=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,iconName)self.
Image_mail_icon:loadTexture(iconTexturePath)self.lb_title:setText(self.mailTepData["mail_title"])if self.mailTepData[
"title_color"]then local c=self.mailTepData["title_color"]local r,g,b=tonumber(string.sub(c,1,2),16),tonumber(string.sub(c,3,
4),16),tonumber(string.sub(c,5,6),16)self.lb_title:setColor(ccc3(r,g,b))else self.lb_title:setColor(ccc3(0xff,0xfa,0x37))end
if self.mailTepData["icon_text"]then self.btn_skip:setVisible(true)else self.btn_skip:setVisible(false)end self.Label_content
:setText(self:fillContent())self.btn_zhanbao:setVisible(self.brid~=nil)local linkId=self.mailTepData["link_target_id"]if self
:checkIsShowFuChouBtnByLinkId(linkId)then self.btn_fuchou:setVisible(true)self.btn_skip:setVisible(false)else self.btn_fuchou
:setVisible(false)end else self.Image_mail_icon:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,
"public_icon_mail_alliance"))self.lb_title:setText(self.subject or lang("translate_342"))self.Label_content:setText(self.
content or"")self.btn_skip:setVisible(false)self.btn_fuchou:setVisible(false)self.btn_zhanbao:setVisible(self.brid~=nil)end
end end function checkIsShowFuChouBtnByLinkId(self,linkId)if linkId==nil then return false end return self.linkFuchouId[
linkId]end function zhanbaoHandler(self)if self.brid then local battleData={}battleData.fightReportId=self.brid self:
playFightReport(battleData)end end function fuchouHandler(self)local cbFn=function(bool)if bool then g.moduleManager.close(g.
panelNameConst.mailPanel)end end if self.linkFuchouId[self.mailTepData["link_target_id"]]==1 and self.robber then self.
mineProxy:jumpToMineByUid(self.robber)cbFn(true)else self.mineCsProxy:jumpToMineByServerIdAndPid(self.robber_server_id,self.
pid,cbFn)end end function clickHandler(self)if g.mailConst.MAIL_PLAYER==self.mail_type then g.moduleManager.open(g.
panelNameConst.mailSendPanel,{name=self.sender_uname,uid=self.sender_uid,quality=3})else local linkId=self.mailTepData[
"link_target_id"]if linkId then local linkData=self.mailTepData["link_target_data"]g.moduleManager.close(g.panelNameConst.
mailPanel)g.linkTargetManager:linkById(linkId,linkData)end end end function playFightReport(self,battleData)local callback=
function(ret)if ret==""then g.alertSuspend:showAlert(lang("translate_664"))return end local t_data={}t_data.battleRecord=ret
FightProxy:decodeFightReport(ret)FightProxy:setFightOperateType({1})g.battleManager:creatFight(g.fightConst.NORMAL_REPORT,
t_data)end g.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(ret)callback(ret,battleData)end,{battleData.
fightReportId})end function setLabel(self,text)self:removeText()local tab,tab2=g.richTextUtil:hypertextToTable(text)self.
label=g.richTextUtil:createRichTextFromTable(tab,CCSize(430,50),tab2)self.label:setAnchorPoint(CCPoint(0,0))self:addChild(
self.label)self.label:setPosition(ccp(150,15))end function removeText(self)if self.label then self.label:
removeFromParentAndCleanup(true)self.label=nil end end function fillContent(self)self.content=self.mailTepData.mail_detail if
self.content==nil or self.content==""then return""end for k,v in ipairs((self.va_extra and self.va_extra.data)or{})do for k2,
v2 in pairs(v)do local exp="%["..k2.."%]"if k2=="items_tpl"then v2=g.priceIconFactory:getNameByTable({g.priceTypeConst.ITEM,
tonumber(v2)or v2})or tostring(v2)end if k2=="mine_time_tpl"then v2=g.timeUtil:getTimeString(v2)end if k2=="brid"then self.
brid=v2 end if k2=="robber"then self.robber=v2 end if k2=="pid"then self.pid=v2 end if k2=="robber_server_id"then self.
robber_server_id=v2 v2=v2%10000 end self.content=string.gsub(self.content,exp,v2)end for index,color in ipairs(self.va_extra.
color)do self.content=string.format(self.content,self:getColorStrByQid(color,index))end end return self.content end function
getColorStrByQid(self,qid,index)if qid==false then qid=self.mailTepData["mail_color"][index]end return g.qualityColourConst.
getColorStrByQid(qid)end function clearData(self)super.clearData(self)self.mailTepData=nil end function setStatu(self)if self
.isOpen then else end end function dispose(self)self.mineProxy=nil self.mineCsProxy=nil super.dispose(self)end function
setSelected(self)end function createInstance(options)return Layout:create()end end end,true)
