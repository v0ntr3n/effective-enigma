local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/mail/MailPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MailProxy=_RM"mail.MailProxy"
MailItemUI=_RM"mail.components.MailItemUI"
curtabIndex=1
listViewAdapter=nil
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=MailProxy:ins()
a.isShowBg=false
if c and type(c)=="table"then
a.curtabIndex=c[1]
a.isShowBg=c[2]
else
a.curtabIndex=c or g.mailConst.MAIL_BTN_ALL
end
a.proxy:checkDataAvialable(function(...)a:initPanel()end)
a:addNoter()
end
function addNoter(a)regNotification(g.noteConst.MAIL_NEW_LOADED,a.newMailHandler,a)end
function removeNoter(a)removeNotification(g.noteConst.MAIL_NEW_LOADED,a)end
function initPanel(a)
g.stat.sendStat(g.pointConst.POINT_MAIL)
a:setBlackBg()
a.proxy:readAllMail()
a.panel=g.baseJsonUI:new("UI_Mail")
a:addWidget(a.panel)
a.uiMailList=a.panel:getUIByName("ListView_mail")
a.image_mainBg=a.panel:getUIByName("Image_mainBg")
a.Label_title=a.panel:getUIByName("Label_title")
a.image_mainBg:setVisible(a.isShowBg)
g.util.addLabelStroke(a.Label_title,ccc3(0x2d,0x1a,0x08))
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={}
local c={}
local d=nil
for e,f in ipairs(a.proxy.tablist)do
local h=a.panel:getUIByName(f)
if e==a.curtabIndex then d=h end
b[h]=function()a:tabClickHandler(e)end
h:setTitleOffsetPosition(ccp(2,5))
c[h]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
end
a.tabButtons:setButtons(b)
a.tabButtons:setTouchBeginSoundMap(c)
a.tabButtons:setDefaultSelect(d)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listViewAdapter=a.listViewAdapter or ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.uiMailList,MailItemUI,125,5,1,740,0)
a:refreshList()
end
function tabClickHandler(a,b)a.curtabIndex=b a:refreshList()end
_B(_M,"createTabEvent",2748,"createTabSound",1921)
function refreshList(a)
local b=a.proxy:getMailList(a.curtabIndex)
a.listViewAdapter:resetData(b)
a.listViewAdapter:selectedIndex(1)
a:_startMotion()
end
_B(_M,"_startMotion",4425,"newMailHandler",158,"rewardSuccess",158)
function dispose(a)
a:removeNoter()
a.listViewAdapter=nil
a.proxy=nil
end
function getName(a)return g.panelNameConst.mailPanel end end)
_R("game/modules/mail/MailProxy",function(...) module(...,_SC"BaseProxy",_PS)
tablist={"Button_all","Button_system","Button_battle","Button_intimate"}
mailMap=nil
_ins=nil
_B(_M,"ins",951)
function ctor(a)a.mailMap={}super.ctor(a)end
function getMailList(a,b)
local c=g.mainData.mailData
if b==g.mailConst.MAIL_BTN_ALL then return c.list_all
elseif b==g.mailConst.MAIL_BTN_PLAYER then return c.list_player
elseif b==g.mailConst.MAIL_BTN_SYSTEM then return c.list_sys
elseif b==g.mailConst.MAIL_BTN_BATTLE then return c.list_battle
end
end
function getMailDetail(a,b)
if a.mailMap[b]then
sendNotification(g.noteConst.MAIL_CONTENT_LOADED,a.mailMap[b])
return
end
local c=function(c)a:mailDetailLoaded(c,b)end
g.network:sendMsg(g.netConst.CS_GET_MAIL_DETAIL,c,{b})
end
function mailDetailLoaded(a,b,c)
local d=g.mainData.mailData
local e=a:getMailTypeById(c)
local f=MailContent:new(c,e,b)
local h=d:getMailElement(c)
f:fillContent(h)
a.mailMap[c]=f
d:openMail(c,b.readTime)
sendNotification(g.noteConst.MAIL_CONTENT_LOADED,f)
end
function sendMail(a,b,c,d,e)
local f=function(b,c)a:onSendMail(b,c,e)end
g.network:sendMsg(g.netConst.CS_SEND_MAIL,f,{b,c,d})
end
function onSendMail(a,b,c,d)
if b["ret"]==ok then
if d then d()end
end
end
function readAllMail(a)
local b=function(b,c)a:onReadAllMail(b,c)end
g.network:sendMsg(g.netConst.CS_MAIL_READALLMAIL,b,nil,false)
end
function onReadAllMail(a)g.mainData.mailData:setAllMailReadTime()end
function getMailTypeById(a,b)return g.mainData.mailData:getMailTypeById(b)end
function essentialData(a)return{g.mainData.userdata,g.mainData.mailData}end end)
_R("game/modules/mail/MailSendPanel",function(...) module(...,_SU"BasePanel",_PS)
EditBox=_RU"EditBox"
MailProxy=_RM"mail.MailProxy"
FriendProxy=_RM"friend.FriendProxy"
function ctor(a,b,c)
a.name=c["name"]
a.uid=c["uid"]
a.quality=c["quality"]
a.proxy=MailProxy:ins()
a.friendProxy=FriendProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_MailPop")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_content=a.panel:getUIByName("Image_content")
a.label_send=a.panel:getUIByName("Label_send")
a.label_sendName=a.panel:getUIByName("Label_sendName")
a.Button_send=a.panel:getUIByName("Button_send")
a.Button_cancel=a.panel:getUIByName("Button_cancel")
a.Button_send:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.Button_cancel:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
if a.quality==nil or a.quality==0 then a.quality=1 end
a.label_sendName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.quality)))
a.label_sendName:setText(a.name)
a:addWidget(a.panel)
a:initInput()
end
function initInput(a)
local b=CCSizeMake(350,150)
local c=CCSizeMake(b.width,b.height)
local d=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a.inputBox=EditBox:new(c,nil,true)
a.inputBox:setPlaceHolder(lang("mail_3"))
a.inputBox:setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setMaxLength(45)
a.inputBox:setAnchorPoint(CCPoint(0.5,0.5))
a.inputBox:setPosition(ccp(572,395))
a:addChild(a.inputBox)
end
function createTabEvent(a)
local b={}
b["Button_send"]=function()
if g.mainData.userdata.vip>=a.friendProxy.chatMailVIP or g.mainData.userdata.level>=a.friendProxy.chatMailLV then
a:send()
else
g.tipsManager:showAlertSuspend(a.friendProxy.chatMailTips)
end
end
b["Button_cancel"]=function()a:close()end
return b
end
function createTabSound(a)
local b={}
b["Button_send"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function send(a)
local b=a.inputBox:getText()
local c=g.stringUtil.utfStrLen(b)
if b==nil or b==""then
g.alertSuspend:showAlert(lang("mail_4"))
elseif c>40 then
g.alertSuspend:showAlert(lang("mail_5"))
else
local d=function()g.alertSuspend:showAlert(lang("mail_6"))a:close()end
a.proxy:sendMail(a.uid,"",b,d)
end
end
function getName(a)return g.panelNameConst.mailSendPanel end
function dispose(a)
a.friendProxy=nil
a.panel=nil
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/mail/components/MailItemUI",function(...) module(...,_SU"BaseListViewCell",_PS)
MailProxy=_RM"mail.MailProxy"
FightProxy=require("game.battle.fight.FightProxy"):ins()
function ctor(a)
a.linkFuchouId={}
a.linkFuchouId[60]=1
a.linkFuchouId[121]=2
a.proxy=MailProxy:ins()
a.mineProxy=require("game.modules.mine.EnMineProxy"):ins()
a.mineCsProxy=require("game.modules.mineCs.EnMineCsProxy"):ins()
a:initLayout()
super.ctor(a)
end
function initLayout(a)
a.tmplate=g.baseJsonUI:new("UI_MailContent")
a.pl_sendName=a.tmplate:getUIByName("Panel_sendName")
a.lb_title=a.tmplate:getUIByName("Label_title")
a.lb_date=a.tmplate:getUIByName("Label_date")
a.btn_skip=a.tmplate:getUIByName("Button_skip")
a.btn_fuchou=a.tmplate:getUIByName("Button_fuchou")
a.btn_zhanbao=a.tmplate:getUIByName("Button_zhanbao")
a.btn_huifu=a.tmplate:getUIByName("Button_huifu")
a.lb_fromName=a.tmplate:getUIByName("Label_fromName")
a.Image_mail_icon=a.tmplate:getUIByName("Image_mail_icon")
a.Label_content=a.tmplate:getUIByName("Label_content")
a.pl_vip=a.tmplate:getUIByName("Panel_vip")
a.pl_vipNum=a.tmplate:getUIByName("Panel_vipNum")
a.vipImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.vipImg:setPosition(ccp(0,3))
a.vipImg:setAnchorPoint(CCPoint(0,0.5));
a.vipImg:setScale(0.6)
a.pl_vipNum:addChild(a.vipImg)
a:addChild(a.tmplate)
a.tmplate:addEvent(a:createTabEvent())
a.tmplate:addTouchBeginSoundMap(a:createTabSound())
a:setSize(CCSize(490,95))
end
function createTabEvent(a)
local b={}
b["Button_skip"]=function()a:clickHandler()end
b["Button_fuchou"]=function()a:fuchouHandler()end
b["Button_zhanbao"]=function()a:zhanbaoHandler()end
b["Button_huifu"]=function()a:clickHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_skip"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fuchou"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanbao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_huifu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
a.data=b
a.brid=nil
a.mail_type=b["mail_type"]
a.mid=b["mid"]
a.sender_uid=b["sender_uid"]
a.sender_uname=b["sender_uname"]
a.va_extra=b["va_extra"]
a.subject=b["subject"]
a.template_id=b["template_id"]
a.recv_time=b["recv_time"]
a.content=b["content"]
local d=g.timeManager:getServerTime()
a.lb_date:setText(g.timeUtil:getFormatPassTime(d-a.recv_time))
a.pl_sendName:setVisible(g.mailConst.MAIL_PLAYER==a.mail_type)
if g.mailConst.MAIL_PLAYER==a.mail_type then
a.pl_sendName:setVisible(g.mailConst.MAIL_PLAYER==a.mail_type)
a.Label_content:setText(a.content)
a.lb_fromName:setText(a.sender_uname)
local e=a.lb_fromName:getSize()
local f=a.lb_fromName:getPositionX()
local h=a.pl_vip:getPositionY()
a.pl_vip:setPosition(ccp(f+e.width,h))
a.lb_title:setText(lang("translate_342"))
local i=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_mail_friend")
a.Image_mail_icon:loadTexture(i)
a.btn_zhanbao:setVisible(false)
a.btn_skip:setVisible(false)
a.btn_fuchou:setVisible(false)
a.btn_huifu:setVisible(true)
a.pl_vip:setVisible(true)
a.vipImg:setText(b["vip"]or 0)
else
a.btn_huifu:setVisible(false)
a.pl_vip:setVisible(false)
a.mailTepData=g.databaseManager.mailReader:getRowById(a.template_id)
local j=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,a.mailTepData["mail_icon"])
a.Image_mail_icon:loadTexture(j)
a.lb_title:setText(a.mailTepData["mail_title"])
if a.mailTepData["title_color"]then
local k=a.mailTepData["title_color"]
local l,m,n=tonumber(string.sub(k,1,2),16),tonumber(string.sub(k,3,4),16),tonumber(string.sub(k,5,6),16)
a.lb_title:setColor(ccc3(l,m,n))
else
a.lb_title:setColor(ccc3(0xff,0xfa,0x37))
end
if a.mailTepData["icon_text"]then
a.btn_skip:setVisible(true)
else
a.btn_skip:setVisible(false)
end
a.Label_content:setText(a:fillContent())
a.btn_zhanbao:setVisible(a.brid~=nil)
local o=a.mailTepData["link_target_id"]
if a:checkIsShowFuChouBtnByLinkId(o)then
a.btn_fuchou:setVisible(true)
a.btn_skip:setVisible(false)
else
a.btn_fuchou:setVisible(false)
end
end
end
function checkIsShowFuChouBtnByLinkId(a,b)
if b==nil then return false end
return a.linkFuchouId[b]
end
function zhanbaoHandler(a)
if a.brid then
local b={}
b.fightReportId=a.brid
a:playFightReport(b)
end
end
function fuchouHandler(a)
local b=function(a)
if a then
g.moduleManager.close(g.panelNameConst.mailPanel)
end
end
if a.linkFuchouId[a.mailTepData["link_target_id"]]==1 and a.robber then
a.mineProxy:jumpToMineByUid(a.robber)
b(true)
else
a.mineCsProxy:jumpToMineByServerIdAndPid(a.robber_server_id,a.pid,b)
end
end
function clickHandler(a)
if g.mailConst.MAIL_PLAYER==a.mail_type then
g.moduleManager.open(g.panelNameConst.mailSendPanel,{name=a.sender_uname,uid=a.sender_uid,quality=3})
else
local b=a.mailTepData["link_target_id"]
if b then
local c=a.mailTepData["link_target_data"]
g.moduleManager.close(g.panelNameConst.mailPanel)
g.linkTargetManager:linkById(b,c)
end
end
end
function playFightReport(a,b)
local c=function(a)
if a==""then
g.alertSuspend:showAlert(lang("translate_664"))
return
end
local b={}
b.battleRecord=a
FightProxy:decodeFightReport(a)
FightProxy:setFightOperateType({1})
g.battleManager:creatFight(g.fightConst.NORMAL_REPORT,b)
end
g.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(a)c(a,b)end,{b.fightReportId})
end
function setLabel(a,b)
a:removeText()
local c,d=g.richTextUtil:hypertextToTable(b)
a.label=g.richTextUtil:createRichTextFromTable(c,CCSize(430,50),d)
a.label:setAnchorPoint(CCPoint(0,0))
a:addChild(a.label)
a.label:setPosition(ccp(150,15))
end
function removeText(a)
if a.label then
a.label:removeFromParentAndCleanup(true)
a.label=nil
end
end
function fillContent(a)
a.content=a.mailTepData.mail_detail
if a.content==nil or a.content==""then return""end
for b,c in ipairs(a.va_extra.data)do
for d,e in pairs(c)do
local f="%["..d.."%]"
if d=="items_tpl"then e=g.priceIconFactory:getNameByTable({g.priceTypeConst.ITEM,e})end
if d=="mine_time_tpl"then e=g.timeUtil:getTimeString(e)end
if d=="brid"then a.brid=e end
if d=="robber"then a.robber=e end
if d=="pid"then a.pid=e end
if d=="robber_server_id"then
a.robber_server_id=e
e=e%10000 end
a.content=string.gsub(a.content,f,e)
end
for h,i in ipairs(a.va_extra.color)do
a.content=string.format(a.content,a:getColorStrByQid(i,h))
end
end
return a.content
end
function getColorStrByQid(a,b,c)
if b==false then
b=a.mailTepData["mail_color"][c]
end
return g.qualityColourConst.getColorStrByQid(b)
end
function clearData(a)super.clearData(a)a.mailTepData=nil end
function setStatu(a)
if a.isOpen then
else
end
end
function dispose(a)
a.mineProxy=nil
a.mineCsProxy=nil
super.dispose(a)
end
_B(_M,"setSelected",2,"createInstance",239) end)
