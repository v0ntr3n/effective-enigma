local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm
_R("game/modules/advConsole/advConsolePanel",function(...) module(...,_SU"BasePanel",_PS)
advConsoleProxy=_RM"advConsole.advConsoleProxy"
proxy=nil
panel=nil
function ctor(a,b)
super.ctor(a,b)
a.proxy=advConsoleProxy:ins()
a.proxy:regPanel(a)
a:initLayout()
a:regNote()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_advConsole")
a:addWidget(a.panel)
a.sendBtn=a.panel:getUIByName("Button_send")
a.closeBtn=a.panel:getUIByName("Button_close")
a.windowLV=a.panel:getUIByName("ListView_window")
a.panel:addEvent(a:createEventTable())
a:createInputBox()
end
function createInputBox(a)
local b=CCSizeMake(950,40)
local c=CCSizeMake(b.width,b.height)
local d="jsonUI/GUI/task_board_finished.png"
a.inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))
a.inputBox:setPosition(ccp(495,40))
a.inputBox:setPlaceHolder("enter cmd here...")
a.inputBox:setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))
a.inputBox:setFontSize(20)
a.inputBox:setFontColor(ccc3(0x84,0x02,0x28))
a.inputBox:setMaxLength(1000)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(-128)
a:addChild(a.inputBox)
end
function createEventTable(a)
local b={}
b["Button_send"]=function()a:sendHandler()end
b["Button_close"]=function()a:close()end
return b
end
function sendHandler(a)
local b=a.inputBox:getText()
local c="1"
if c=="cls"then
a.windowLV:removeAllItems()
elseif c==""then
local d="/Users/pmodel/Documents/SG2/sg2/project/trunk/".."Resources/scripts/commands.txt"
local e=io.lines(d)
local function f()
local b=e()
if b==nil or b==""then
return
end
local c=a.proxy:processCMD(unpack(g.util:splitBy(b,"[^ ]+")))
print(g.util:tableToString(c))
a:show(c)
end
f()
elseif c=="exe"then
local h="/Users/pmodel/Documents/SG2/sg2/project/trunk/".."Resources/scripts/commands.txt"
local i=io.lines(h)
local function j()
local b=i()
if b==nil or b==""then
return
end
a.proxy:sendCommand(b,function(b)
a:show(g.util:tableToString(b))
j()
end)
end
j()
elseif c=="1"then
a:clearAllPanel()
else
cmdTb=g.util:splitBy(c,"[^ ]+")
a:show(a.proxy:processCMD(unpack(cmdTb)))
end
end
function clearAllPanel(a)
print("yxw print ---- 开始清理")
for b,c in pairs(package.loaded)do
if not string.find(tostring(b),"Data")and
not string.find(tostring(b),"Proxy")and
not string.find(tostring(b),"Reader")and
not string.find(tostring(b),"Dto")and
not string.find(tostring(b),"Manager")then
local d=string.gsub(b,"/",".")
if string.find(tostring(d),"game.modules")then
if g.moduleManager:checkHasOpenPanel(d)then
print("yxw print ---- 已经打开，无法移除",d)
else
package.loaded[b]=nil
print("yxw print ---- 清理了",d)
end
end
end
end
print("yxw print ---- 清理完成")
end
function show(a,b)
local c=Label:create()
c:setText(b)
local d=c:getSize()
local e=math.ceil(d.width/1050)
local f
if d.height>e*15 then
f=d.height
else
f=e*15
end
c:setSize(CCSize(1050,f))
c:ignoreContentAdaptWithSize(false)
a.windowLV:setDirection(SCROLLVIEW_DIR_VERTICAL);
a.windowLV:pushBackCustomItem(c)
a.windowLV:jumpToBottom()
end
function getName(a)return g.panelNameConst.advConsolePanel end
_B(_M,"clear",992)
function showLog(a,b)a:show(b.data)end
function regNote(a)regNotification(g.noteConst.NOTE_ADVCONSOLE_SHOWLOG,a.showLog,a)end
function removeNote(a)removeNotification(g.noteConst.NOTE_ADVCONSOLE_SHOWLOG,a)end end)
_R("game/modules/advConsole/advConsoleProxy",function(...) module(...,_SC"BaseProxy",_PS)network=require("system.Network")_ins=nil
_B(_M,"ins",951)
function ctor(a,b)
super.ctor(a,b)
a.commandMap={}
local c=function(a)
ret=""
for b,c in ipairs(a)do
local d=string.format("return %s",c)
local e=loadstring(d)()
if type(e)=="table"then
ret=string.format("%s\n%s",ret,g.util:tableToString(e))
else
ret=string.format("%s %s",ret,tostring(e))
end
end
return ret
end
a.commandMap["get"]=c
local d=function(a)
ret=""
for b,c in ipairs(a)do
local d=string.format("%s",c)
local e=loadstring(d)()
if type(e)=="table"then
ret=string.format("%s\n%s",ret,g.util:tableToString(e))
else
ret=string.format("%s %s",ret,tostring(e))
end
end
return ret
end
a.commandMap["gets"]=d
local e=function(a)
local b=string.format("return _G[\"%s\"].%s",a[1],a[2])
local c=loadstring(b)()
return tostring(c)
end
a.commandMap["getG"]=e
local f=function(a)
local b=string.format("%s = %s",a[1],a[2])
loadstring(b)()
return"ok"
end
a.commandMap["set"]=f
local h=function(a)
local b=string.format("return CCFileUtils:sharedFileUtils():fullPathForFilename(\"%s\")",a[1])
return loadstring(b)()
end
a.commandMap["getPath"]=h
local i=function(a)
local b
if a[3]then
b=string.format("return g.databaseManager.%sReader:getRowById(%s).%s",a[1],a[2],a[3])
else
b=string.format("return g.databaseManager.%sReader:getRowById(%s)",a[1],a[2])
end
local c=loadstring(b)()
return g.util:myToString(c)
end
a.commandMap["getDb"]=i
local j=function(b)
local c=function()
print("SDKcallback")
end
local d=tonumber(b[1])
if d==1 then
g.SDKUtil.login(c)
elseif d==2 then
g.SDKUtil.logout(c)
elseif d==3 then
c=function(a)
local b=a.root.item
local c=a.root.notice
for d,e in ipairs(b)do
print(e.name,e.openDateTime,e.host,e.port)
end
end
g.SDKUtil.getServerList(c)
elseif d==4 then
g.SDKUtil.getHash(c,"90000001")
elseif d==5 then
elseif d==6 then
g.SDKUtil.showToolBar()
elseif d==7 then
g.SDKUtil.hideToolBar()
elseif d==8 then
g.SDKUtil.pay("1","100","00","金币")
elseif d==9 then
local e={}
local f=g.config.screenSize
local h=g.config.logicSSize
local i=g.config.designSize
local j=CCSize(g.config.fixSize.width,g.config.fixSize.height)
e.url="http://mapisg2.staging.zuiyouxi.com/phone/supernotice?pl=develop&gn=xsg&os=ios&action=get&returntype=tpl&reserve01=1&reserve02=1&serverKey=pirate90000001&browser_width=221.5"
local k,l,m,n=620,430,258,86
e.webW=tostring(k*f.width/h.width)
e.webH=tostring(l*f.height/h.height)
e.webPx=tostring((m+(i.width-j.width)/2+(h.width-i.width)/2)*f.width/h.width)
e.webPy=tostring((n+(i.height-j.height)/2+(h.height-i.height)/2)*f.height/h.height)
e.showCloseBtn="0"
e.showBg="0"
g.SDKUtil.openCustomWebView(e)
elseif d==10 then
g.SDKUtil.closeCustomWebView()
elseif d==11 then
g.SDKUtil.getNotice(c)
elseif d==12 then
elseif d==13 then
c=function(a)
CCMessageBox("分享成功","错误")
end
g.SDKUtil.share(nil,c)
elseif d==14 then
g.SDKUtil.openUrl("https://www.baidu.com")
elseif d==15 then
g.SDKUtil.pay("1","100","00","金币")
elseif d==16 then
print(g.SDKUtil.getUUID())
elseif d==17 then
local o={
action="question",
content="卡 222",
class_id="1"
}
g.SDKUtil.question(c,o)
elseif d==18 then
local p={
action="answer",
}
g.SDKUtil.question(c,p)
elseif d==19 then
g.SDKUtil.getVersionInfo(c,"1.0.0","1.0.0")
elseif d==20 then
g.SDKUtil.getLoginedServerInfo(c,g.pid)
elseif d==21 then
local q={
path=CCFileUtils:sharedFileUtils():fullPathForFilename("movie/openingFilm.mp4"),
orientation="2",
icon=CCFileUtils:sharedFileUtils():fullPathForFilename(g.SDKUtil.getPlatformDir().."platform_tiaoguodonghua.png")
}
g.SDKUtil.playVideo(q,c)
elseif d==22 then
print("getUserCenterName",g.SDKUtil.getUserCenterName())
elseif d==23 then
g.SDKUtil.enterUserCenter()
elseif d==24 then
local r=g.SDKUtil.getDeviceInfo()
print("hhs ",g.util:tableToString(r))
elseif d==25 then
g.SDKUtil.getBrowseActive(c)
elseif d==26 then
g.SDKUtil.sendInformationToPlatform("1")
elseif d==27 then
g.SDKUtil.getAppleReview(c)
elseif d==28 then
g.SDKUtil.addNotification("key_001","快去吃烧鸡",os.time()+20)
elseif d==29 then
g.SDKUtil.cancelNotificationById("key_001")
g.SDKUtil.addNotification("key_001","快去吃烧鸡",os.time()+20)
elseif d==30 then
g.SDKUtil.clearAllNotification()
g.SDKUtil.addNotification("key_001","快去吃烧鸡",os.time()+20)
elseif d==31 then
local s=function(b)
a.panel:show(g.util:tableToString(b))
end
g.SDKUtil.getLocalAccount(s)
elseif d==99 then
g.pid="612008fb8976b0cb"
g.noticeData={
["desc"]=0,
["url"]="https://www.baidu.com",
["open"]=0,
}
g.loginHash={
["hash"]="69d074c02ed25b3d4f40e079f13d6c28",
["feignRoleId"]="343942",
["returngold"]=0,
["timestamp"]=1473146863,
["openDateTime"]="2015-07-02-10-00-00",
["qid"]="123test",
["uuid"]="C14FDCED-2F29-435E-932F-273671F6B985",
["pid"]="e1a8eb2ba17ebfd9",
["host"]="192.168.1.228",
["offset"]="-480",
["serverID"]="game90000001",
["ptype"]=0,
["mergeServerTime"]=0,
["port"]="7788",
["AMF"]=3,
["plosgn"]=3,
}
g.server={
["show"]=1,
["tj"]=0,
["new"]=0,
["openDateTime"]=1436666400,
["name"]="孙悦测试服",
["hot"]=1,
["host"]="192.168.1.229",
["serverIndex"]=2,
["groupid"]="90000001",
["group"]="game90000001",
["mergeServerTime"]=0,
["status"]=1,
["openPrize"]="0",
["port"]=7777,
}
print("data for sdk init ok")
end
end
a.commandMap["sdk"]=j
local k=function(a)
reload()
end
a.commandMap["reload"]=k
local l=function(a)
CCMessageBox(tostring(os.date()),"错误")
end
a.commandMap["getTime"]=l
local m=function(a)
g.SDKUtil.clearAddiction({})
end
a.commandMap["clearAddiction"]=m
local n=function(a)
return CCUserDefault:sharedUserDefault():getStringForKey("UUID")
end
a.commandMap["getUUID"]=n
local o=function(a)
local b="/Users/pmodel/Documents/SG2/sg2/project/trunk/".."Resources/scripts/commands.txt"
for c in io.lines(b)do
print(c)
end
return temp
end
a.commandMap["exe"]=o
end
function regPanel(a,b)a.panel=b end
_B(_M,"removePanel",118)
function processCMD(a,b,...)
local c=a.commandMap[b]
if c then
return(c)({...})
else
return"error input"
end
end
_B(_M,"sendCommand",4678)
function onSendCommand(a,b,c,d)d(b)end end)
