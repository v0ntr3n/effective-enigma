local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su
_R("game/modules/test/VoiceTestPanel",function(...) module(...,_SU"BasePanel",_PS)recordUtil=require("utils.RecordUtil")
function ctor(a)a:setOutSideClose(true);a:initLayout();end
function initLayout(a)
a.panel=Layout:create();
a:addWidget(a.panel);
a:voiceTest();
end
_B(_M,"createVoice",2)
function textOutline(a)
a.lblIconNum=Label:create()
a.lblIconNum:setFontSize(40)
a.lblIconNum:setColor(ccc3(0xff,0xff,0))
a.lblIconNum:setAnchorPoint(CCPoint(0.5,0.0))
a.lblIconNum:setPosition(ccp(578,300))
a.lblIconNum:setText("fs")
a.panel:addChild(a.lblIconNum)
a.zuo=Label:create()
a.zuo:setFontSize(40)
a.zuo:setColor(ccc3(0xff,0,0))
a.zuo:setAnchorPoint(CCPoint(0.5,0.0))
a.zuo:setPosition(ccp(578,300))
a.zuo:setText("发送惇墩")
a.shang=Label:create()
a.shang:setFontSize(40)
a.shang:setColor(ccc3(0xff,0,0))
a.shang:setAnchorPoint(CCPoint(0.5,0.0))
a.shang:setPosition(ccp(578,350))
a.shang:setText("123456789")
a.panel:addChild(a.shang)
end
function openChangeNum(a,b,c)
local d=0;
local function e(a,c)
if c==0 then
local e=tolua.cast(a,"TextField")
local f=CCDirector:sharedDirector():getWinSize()
e:runAction(CCMoveBy:create(0.225,CCPoint(0,50)))
if d>0 then
end
d=d+1
elseif c==1 then
local g=tolua.cast(a,"TextField")
local h=CCDirector:sharedDirector():getWinSize()
g:runAction(CCMoveBy:create(0.175,CCPoint(0,-50)))
local i=g:getStringValue()
b:setText(i)
elseif c==2 then
elseif c==3 then
end
end
local f=TextField:create()
f:setTouchEnabled(true)
f:setFontSize(40)
f:setPlaceHolder("输入输入输入输入输入")
f:setPosition(ccp(578,500))
f:addEventListenerTextField(e)
a.panel:addChild(f)
end
function anima(a)
local b={}
for c=1,5 do
local d=ImageView:create()
d:setTouchEnabled(true);
d:loadTexture("gameImage/icon/item/11001.png")
d:setPosition(ccp(c*d:getContentSize().width,100))
a.panel:addChild(d)
table.insert(b,d)
end
end
function scaleIMGTest(a)
local b=ImageView:create()
b:setTouchEnabled(true);
b:loadTexture("gameImage/icon/item/11001.png")
local function c(...)
print("点到了点到了")
end
b:addTouchEventListener(c)
a.panel:addChild(b)
b:ignoreContentAdaptWithSize(false)
b:setPosition(ccp(750,100))
local d=b:getSize()
local e=string.format("contentSize:%s,%s .size:%s,%s",b:getContentSize().width,b:getContentSize().height,b:getSize().width,b:getSize().height)
print(e)
b:setSize(CCSizeMake(60,60));
b:setScale(2)
local f=string.format("contentSize:%s,%s .size:%s,%s",b:getContentSize().width,b:getContentSize().height,b:getSize().width,b:getSize().height)
CCMessageBox(f,"ddddd")
end
function scaleLayoutTest(a)
local b=Layout:create()
b:setTouchEnabled(true);
b:setSize(CCSizeMake(60,60));
b:setPosition(ccp(750,100))
b:setScale(2);
local function c(...)
print("点到了点到了")
end
b:addTouchEventListener(c)
end
function drawTest(a)
local b=CCSizeMake(g.config.fixSize.width,g.config.fixSize.height)
local c=CCDrawNode:create();
c:setPosition(ccp(0,0))
a.panel:addNode(c,10);
local d={CCPoint(b.height/4,0),CCPoint(b.width,b.height/5),CCPoint(b.width/3*2,b.height)};
c:drawPolygon(d,3,ccc4FFromccc4B(ccc4(255,0,0,127)),4,ccc4FFromccc4B(ccc4(0,0,255,255)));
for e=0,10 do
c:drawDot(ccp(b.width/2,b.height/2),10*(10-e),ccc4f(math.random(0,1),math.random(0,1),math.random(0,1),1));
end
c:drawSegment(ccp(20,b.height),ccp(20,b.height/2),10,ccc4f(0,1,0,1));
c:drawSegment(ccp(10,b.height/2),ccp(b.width/2,b.height/2),40,ccc4f(1,0,1,0.5));
end
function voiceTest(a)
local function b(b,c)
if 0==c then
g.recordUtil.startRecord()
print("语音开始")
elseif 1==c then
elseif 2==c then
local d,e=g.recordUtil.stopRecord(true,function(b,c)
if(tonumber(b)==0 and tonumber(c.ret)==0)then
print("data",c.ret,c.id,_G.type(c.id))
g.util:performWithDelay(a.panel,function()
g.recordUtil.getSvrRecordTextById(c.id,function(b)
a.label:setText(b)
print("识别数据",b)
end)
end,10)
g.recordUtil.playRecordBy(c.id,function(...)print("语音",...)end)
else
print("语音上传失败",b,c.ret)
return
end
end)
print("语音时间",e)
print("语音数据结束");
elseif 3==c then
print("取消录音");
g.recordUtil.stopRecord(false)
end
end
a.voiceBtn=Button:create()
a.label=Label:create()
a.label:setPosition(ccp(400,300))
a.label:setText("语音识别")
a.voiceBtn:setTouchEnabled(true)
a.voiceBtn:setPressedActionEnabled(true)
a.voiceBtn:loadTextures("jsonUI/uiSource/UI_Task/task_button.png","jsonUI/uiSource/UI_Task/task_button_press.png","jsonUI/uiSource/UI_Task/task_button_press.png")
a.voiceBtn:setAnchorPoint(ccp(0,0))
a.voiceBtn:setPosition(ccp(300,300))
a.voiceBtn:addTouchEventListener(b)
a.panel:addChild(a.voiceBtn)
a.panel:addChild(a.label)
end
function getName(a)return g.panelNameConst.voiceTestPanel end end)
