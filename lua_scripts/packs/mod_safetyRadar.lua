local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RU=
_P.ru _R("game/modules/safetyRadar/SafetyRadarPanel",function(...)module(...,_SU"BasePanel",_PS)SafetyRadarProxy=_RM
"safetyRadar.SafetyRadarProxy"SafetyRadarListCell=_RM"safetyRadar.cell.SafetyRadarListCell"tableListItem=_RM
"safetyRadar.cell.SafetyRadarTableListCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"_B(_M,"dispose",994)
function ctor(a)super.ctor(a)a.argsData={}a.keys={}a.proxy=SafetyRadarProxy:ins()a:initLayout()a:initBtn()a:resetBtnState()a:
addNoter()a:initListView()end function addNoter(a)regNotification("sendSafetyRadarListCellSelected",a.refreshItem,a)end
function removeNoter(a)removeNotification("sendSafetyRadarListCellSelected",a)end function refreshItem(a,b)a.argsData=b.data
a.inputBox:setText(a.argsData["method"])local c=1 if a.argsData["args"][1]then for d=1,6 do local e=a.argsData["args"][d]a.
inputBoxTab[d]:setText(lang("translate_3557")..d)a:setArgs(d,e)end else a.keys={}for f,g in pairs(a.argsData["args"])do local
h=g if c>6 then return end a.keys[c]=f a.inputBoxTab[c]:setText(lang("translate_3557")..g)a:setArgs(c,h)c=c+1 end end end
function argsBtnHandler(a,b)local c=function(b,c)a:setInputBoxTouchPriority(true)a:setArgs(b,c)end local d={args=a.argsData,
index=b,callback=c}g.moduleManager.open(g.panelNameConst.safetyRaderSecondPanel,d)a:setInputBoxTouchPriority(false)end
function setInputBoxTouchPriority(a,b)for c,d in ipairs(a.inputBoxTab)do d:setTouchEnabled(b)end end function setArgs(a,b,c)a
.argsBtns[b]:setVisible(false)a.inputBoxTab[b]:setTouchEnabled(true)if type(c)~="table"then a.inputBoxTab[b]:setText(
tostring(c))return end a.inputBoxTab[b]:setTouchEnabled(false)a.argsBtns[b]:setVisible(true)local d=g.util:tableToString(c)a.
inputBoxTab[b]:setText(d)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_sr_bg")a:addWidget(a.panel)a.ListView_list=a.
panel:getUIByName("ListView_main")a.inputBox=a:createInputBox()a.inputBox:setPosition(850,590)a.inputBox:setPlaceHolder(lang(
"translate_3559"))a.panel:addNode(a.inputBox,2)a.inputBoxTab={}for b=1,6 do a.inputBoxTab[b]=a:createInputBox()a.inputBoxTab[
b]:setPosition(800,590-60*b)a.inputBoxTab[b]:setPlaceHolder(lang("translate_3557")..b)a.panel:addNode(a.inputBoxTab[b],1)end
end function createInputBox(a)local b=g.resPathConst.PublicSource.."bg/public_bg_number2.png"local c=CCEditBox:create(CCSize(
400,55),CCScale9Sprite:create(b))c:setFont("FZY4JW--GB1-0.ttf",22)c:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))c:
setFontColor(ccc3(0xa1,0x93,0x8a))c:setInputMode(kEditBoxInputModeSingleLine)c:setReturnType(kKeyboardReturnTypeSend)c:
setTouchPriority(a:getTouchPriority()-128)return c end function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter
:new()a._listViewAdapter:regUI(a.ListView_list,SafetyRadarListCell,50,5,1,50,0)local b=a.proxy:getMsg()a._listViewAdapter:
resetData(b)if#b>0 then a._listViewAdapter:selectedIndex(#b)end end _B(_M,"showBtn",3415)function initBtn(a)local b=require(
"ui.Button")local c={"jsonUI/publicSource/button/public_button_xuanqu.png","",""}a.srBtn=b:new{title=lang(lang(
"translate_3560")),onClick=function()a:capture()end,bgs=c,}a:showBtn(a.srBtn,ccp(900,100))a.resetBtn=b:new{title=lang(lang(
"translate_3561")),onClick=function()a:resetCapture()end,bgs=c,}a:showBtn(a.resetBtn,ccp(650,100))a.sendBtn=b:new{title=lang(
lang("translate_138")),onClick=function()a:sendMsg()end,bgs=c,}a:showBtn(a.sendBtn,ccp(1050,100))a.sendBtn=b:new{title=lang(
lang("ui_2568")),onClick=function()a:close()end,bgs=c,}a:showBtn(a.sendBtn,ccp(500,100))a.showTipsBtn=b:new{title=lang(lang(
"translate_3562")),onClick=function()a:showTipsBtnHandler()end,bgs=c,}a:showBtn(a.showTipsBtn,ccp(650,30))a:setTipsBtnState()
a.argsBtns={}for d=1,6 do local e=b:new{title=lang("table"),onClick=function()a:argsBtnHandler(d)end,bgs=c,}a:showBtn(e,ccp(
1050,560-60*d))a.argsBtns[d]=e end end function showTipsBtnHandler(a)a.proxy.isShowCbTips=not a.proxy.isShowCbTips a:
setTipsBtnState()end function setTipsBtnState(a)local b=""if a.proxy.isShowCbTips then b=lang("translate_3562")else b=lang(
"translate_3563")end a.showTipsBtn:setTitleText(b)end function capture(a)if a.proxy.isCaptureMsg then a.proxy:
closeCaptureMsg()else a.proxy:openCaptureMsg()end a:resetBtnState()end function resetCapture(a)a.proxy.msgs_unused={}end
function resetBtnState(a)local b=""if a.proxy.isCaptureMsg then b=lang("translate_3564")else b=lang("translate_3565")end a.
srBtn:setTitleText(b)end function sendMsg(a)a.argsData["method"]=a.inputBox:getText()if a.argsData["args"]==nil then a.
argsData["args"]={}for b=1,6 do a.argsData["args"][b]=a.inputBoxTab[b]:getText()end elseif a.argsData["args"][1]then for c=1,
6 do local d=a.argsData["args"][c]if type(d)~="table"then a.argsData["args"][c]=a.inputBoxTab[c]:getText()end end else for e=
1,6 do local f=a.argsData["args"][e]if type(f)~="table"then if e<=#a.keys then a.argsData["args"][a.keys[e]]=a.inputBoxTab[e]
:getText()end end end end a.proxy:sendMsg(a.argsData["method"],a.argsData["args"])end function getName(a)return g.
panelNameConst.safetyRadarPanel end end)_R("game/modules/safetyRadar/SafetyRaderSecondPanel",function(...)module(...,_SU
"BasePanel",_PS)tableListItem=_RM"safetyRadar.cell.SafetyRadarTableListCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.argsData=c["args"]a.index=c["index"]a.callback=c["callback"]a
:initLayout()a:setOutSideClose(true)end function initLayout(a)a.tableInputBox=g.baseJsonUI:new("UI_rewardCenter_main")a:
addWidget(a.tableInputBox)a.table_list=a.tableInputBox:getUIByName("ListView_1")a.lb_title=a.tableInputBox:getUIByName(
"Label_title")a.lb_title:setText("table"..a.index)a.tableInputBox:getUIByName("Label_reward"):setText(" ")a.tableInputBox:
getUIByName("Label_remind"):setText(" ")a.tableInputBox:getUIByName("Label_rewardNum"):setText(" ")a.Button_all=a.
tableInputBox:getUIByName("Button_all")a.Button_all:setTitleOffsetPosition(ccp(0,2))a.Button_all:setTitleText(lang(
"translate_3558"))a.tableInputBox:addEvent(a:createTabEvent())if type(a.argsData)~="table"then a.argsData={}end if type(a.argsData["args"])~="table"then a.argsData["args"]={}end if type(a.argsData["args"][a.index])~="table"then a.argsData["args"][a.index]={}end local b=a.argsData["args"][a.index]a:initTableListView(b)
end function createTabEvent(a)local b={}b["Button_all"]=function(...)a:close()end return b end function close(a)a:
resetCurTableArgs()super.close(a)end function resetCurTableArgs(a)if not a._tableListViewAdapter then return end local b=a._tableListViewAdapter:getShowAllCell()local c={}
for d,e in ipairs(b)do c[d]=e:getTableValue()end local f=g.util:tableToString(c)a.argsData["args"][a.index]=c if type(a.callback)=="function"then a.callback(a.
index,a.argsData["args"][a.index])end end function initTableListView(a,b)a._tableListViewAdapter=ListViewWithBaseCellAdapter:new(
)a._tableListViewAdapter:regUI(a.table_list,tableListItem,55,5,1,55,0)a._tableListViewAdapter:resetData(type(b)=="table"and b or{})end function
getName(a)return g.panelNameConst.safetyRaderSecondPanel end end)_R("game/modules/safetyRadar/cell/SafetyRadarListCell",
function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",1019)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_sr_cell")a:addChild(a.panel)a.Label_txt=a.panel:getUIByName("Label_1")a.Panel_touch=a.panel:getUIByName("Panel_touch")a.
panel:addEvent(a:createTabEvent())end _B(_M,"createTabEvent",2665)function setData(a,b)super.setData(a,b)a.Label_txt:setText(
b["method"])end function setSelected(a)if a.isSelect then return end sendNotification("sendSafetyRadarListCellSelected",a.
data)a.Label_txt:setColor(ccc3(0xa1,0x93,0x8a))end function cancelSelected(a)a.isSelect=false a.Label_txt:setColor(ccc3(0xff,
0xff,0xff))end end)_R("game/modules/safetyRadar/cell/SafetyRadarTableListCell",function(...)module(...,_SU"BaseListViewCell",
_PS)_B(_M,"ctor",1019)function initlayout(a)a.inputBoxKey=a:createInputBox(CCSize(200,55))a.inputBoxKey:setPosition(100,26)a.
inputBoxKey:setPlaceHolder("key")a:addNode(a.inputBoxKey,1)a.inputBoxaValue1=a:createInputBox(CCSize(200,55))a.
inputBoxaValue1:setPosition(300,26)a.inputBoxaValue1:setPlaceHolder("Value")a:addNode(a.inputBoxaValue1,1)a.inputBoxaValue2=a
:createInputBox(CCSize(200,55))a.inputBoxaValue2:setPosition(500,26)a.inputBoxaValue2:setPlaceHolder("Value")a:addNode(a.
inputBoxaValue2,1)end function showBtn(a,b,c)b:setAnchorPoint(ccp(0.5,0))b:setPosition(c)a:addChild(b)end function
argsBtnHandler(a)print(a:getTableValue(),"=========SafetyRadarTableListCell=====")end function createInputBox(a,b)local c=g.
resPathConst.PublicSource.."bg/public_bg_number2.png"local d=CCEditBox:create(b or CCSize(400,55),CCScale9Sprite:create(c))d:
setFont("FZY4JW--GB1-0.ttf",22)d:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))d:setFontColor(ccc3(0xa1,0x93,0x8a))d:
setInputMode(kEditBoxInputModeSingleLine)d:setReturnType(kKeyboardReturnTypeSend)d:setTouchPriority(-128)return d end
function getTableValue(a)a.tab={}if a.isTable then a.tab[1]=a.inputBoxKey:getText()a.tab[2]=a.inputBoxaValue1:getText()a.tab[
3]=a.inputBoxaValue2:getText()else a.tab=a.inputBoxaValue1:getText()end return a.tab end function setData(a,b,c)super.
setData(a,b,c)a.isTable=type(b)=="table"if not a.isTable then a.inputBoxKey:setText(lang("translate_3557")..c)a.
inputBoxaValue1:setText(b)a.inputBoxaValue2:setVisible(false)return end a.inputBoxKey:setText(b[1])a.inputBoxaValue1:setText(
b[2])a.inputBoxaValue2:setText(b[3])a.inputBoxaValue2:setVisible(true)end end)
