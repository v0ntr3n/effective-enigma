local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm
_R("game/modules/console/ConsolePanel",function(...) module(...,_SU"BasePanel",_PS)
ConsoleProxy=_RM"console.ConsoleProxy"
proxy=nil
panel=nil
function ctor(a,b,c)
super.ctor(a,b)
a._isCheckRes=c==2
a._isPlayBattle=c==3
a.proxy=ConsoleProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Console")
a:addWidget(a.panel)
a.btn=a.panel:getUIByName("Button_3")
a.btn:setTitleText("发送")
a.panel:addEvent(a:createEventTable())
a.label=a.panel:getUIByName("Label_11")
a.proxy.lable=a.lable
a:createInputBox()
end
function createInputBox(a)
local b=CCSizeMake(1000,50)
local c=CCSizeMake(b.width,b.height)
local d="jsonUI/GUI/task_board_finished.png"
a.inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))
a.inputBox:setPosition(ccp(500,550))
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
b["Button_3"]=function()a:sendHandler()end
b["Button_2"]=function()a:closeHandler()end
return b
end
_B(_M,"closeHandler",1098)
function sendHandler(a)
if not a._isCheckRes and not a._isPlayBattle then
a.label:setText(" ")
local b=a.inputBox:getText()
if(b=="lp.begin")then
a.proxy:lpBegin()
a.label:setText("luaprofiler开始记录日志")
return
elseif(b=="lp.stop")then
a.proxy:lpStop()
a.label:setText("luaprofiler停止记录日志")
return
end
if string.sub(b,1,4)=="path"then
a.label:setText(g.writablePath)
print("可写路径:"..g.writablePath)
else
a.proxy:sendCommand(b,function(b)a:updateLabel(b)end)
a.inputBox:setText("")
end
else
if a._isPlayBattle then
local c=a.inputBox:getText()
if c==""then
g.alertSuspend:showAlert("请输入战报id")
else
g.battleManager:playFightReport({fightReportId=tonumber(c)})
end
elseif a._isCheckRes then
local d=a.inputBox:getText()
a:checkRes(d)
end
end
end
function updateLabel(a,b)
local c=""
if(type(b)=="string")then
a.label:setText(b)
elseif(type(b)=="table")then
c=g.util:tableToString(b)
a.label:setText(c)
end
end
function getName(a)return g.panelNameConst.consolePanel end
function checkRes(a,b)
a.label:setText("开始查找:"..b)
a._result={}
local c=CCFileUtils:sharedFileUtils()
local d=c:getWritablePath()
local e=d.."Resources/res"
a:checkResByPath(b,e)
end
function checkResByPath(a,b,c)
local d=c
local e=GameUtil:readdir(c)
for f=0,e:count()-1 do
local g=tolua.cast(e:objectAtIndex(f),"CCString"):getCString()
local h=a:getExtension(g)
if not h then
local i=d.."/"..g
a:checkResByPath(b,i)
else
local j=a:getFileName(g)
local k=a:getFileName(b)
if j==k then
local l=d.."/"..g
table.insert(a._result,l)
a:updateLabel(a._result)
end
end
end
end
function getFileName(a,b)
local c=b:match(".+()%.%w+$")
if(c)then
return b:sub(1,c-1)
else
return b
end
end
function getExtension(a,b)return b:match(".+%.(%w+)$")end end)
_R("game/modules/console/ConsoleProxy",function(...) module(...,_SC"BaseProxy",_PS)
network=require("system.Network")
luaprofiler_state=nil
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.luaprofiler_state=false end
_B(_M,"sendCommand",4678,"onSendCommand",1531)
function lpBegin(a)
if(a.luaprofiler_state==false)then
require("luaprofiler")
local b=luaprofiler.start(g.writablePath.."profile.csv")
a.luaprofiler_state=true
print("luaprofiler初始化完成")
end
luaprofiler.clearLog()
luaprofiler.beginFastLog()
print("luaprofiler开始记录日志")
end
function lpStop(a)
luaprofiler.stopFastLog()
print("luaprofiler结束检测准备获取结果...")
local b=luaprofiler.getLogResult()
luaprofiler.clearLog()
luaprofiler.stop()
print("结果获取成功,准备进行排序....")
table.sort(b,function(a,b)
return tonumber(a.sumtotal)>tonumber(b.sumtotal)
end)
print("结果获取成功,准备写入文件....")
local c=assert(io.open(CCFileUtils:sharedFileUtils():getWritablePath().."taskpro.csv",'w'))
c:write(string.format("%s   ,%s   ,%s   ,%s   ,%s   ,%s   \n","name","call","sumlocal","sumtotal","maxlocal","maxtotal"))
for d,e in ipairs(b)do
c:write(string.format("%s   ,%d   ,%.5f   ,%.5f   ,%.5f   ,%.5f   \n",e.name,e.callnum,e.sumlocal,e.sumtotal,e.maxlocal,e.maxtotal))
end
c:close()
a.luaprofiler_state=false
print("luaprofiler停止记录日志,可写路径:"..g.writablePath)
end end)
