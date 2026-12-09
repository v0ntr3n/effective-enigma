local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/envelope/EnEnvelopeProxy",function(...)module(...,seeall("lib.Class"),_PS)
EnvelopeProxy=_RM"envelope.EnvelopeProxy"_B(_M,"ins",951)function ctor(a)super.ctor(a)a.envelopeProxy=EnvelopeProxy:ins()end
function openEnvelope(a,b,c)a.envelopeProxy:openEnvelope(b,c)end end)_R("game/modules/envelope/EnvelopeEmptyPanel",function()
return function(...)module(...,seeall("ui.BasePanel"),package.seeall)EnvelopeProxy=require(
"game.modules.envelope.EnvelopeProxy"):ins()function ctor(self,options,data)super.ctor(self,options)self.initData=data self:
initPanel()end function initPanel(self)self.panel=g.baseJsonUI:new("UI_envelope_empty")self:addWidget(self.panel)self:
initComp()self:setBlackBg()end function initComp(self)self.recordBtn=self.panel:getUIByName("Button_record")self.confirmBtn=
self.panel:getUIByName("Button_confirm")self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:
createTabSound())end function createTabEvent(self)local tab={}tab["Button_record"]=function()local initData=self.initData self:close()if initData then g.moduleManager.open(g.panelNameConst.envelopeFetchListPanel,{data=initData,isPlayMotion=false})end end tab[
"Button_confirm"]=function()self:close()end return tab end function createTabSound(self)local tab={}tab["Button_record"]=g.
soundConst.SOUND_UI_NORMAL_BACK tab["Button_confirm"]=g.soundConst.SOUND_TX_UI_BUZHEN return tab end function getName(self)
return g.panelNameConst.envelopeEmptyPanel end function clear(self)super.clear(self)end end end,true)_R(
"game/modules/envelope/EnvelopeFetchItem",function(...)module(...,_SU"BaseListViewCell",_PS)UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_envelope_record_cell")a:addChild(a.panel)a.headPnl=a.panel:
getUIByName("Panel_head")a.nameLab=a.panel:getUIByName("Label_name")a.goldLab=a.panel:getUIByName("Label_gold")a.bestImg=a.
panel:getUIByName("Image_best")a.guildLab=a.panel:getUIByName("Label_guildName")g.util.addLabelStrokeHex(a.nameLab,"000000",1
)end function setData(a,b,c)if c==1 then a.bestImg:setVisible(true)else a.bestImg:setVisible(false)end a.nameLab:setText(b.
uname)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))a.goldLab:setText(string.format(lang(
"envelope_1"),b.gold))if b.guild_name then a.guildLab:setText(string.format("[%s]",b.guild_name))else a.guildLab:setText("")
end local d=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b.utid,1,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.
TIPS_TYPE_NONE)a:addUserHead(d)end function addUserHead(a,b)a:removeUserHead()a.userHead=b if a.userHead then a.headPnl:
addChild(a.userHead)end end _B(_M,"removeUserHead",2258)function playMoveMotion(a)UIEffectUtil:playFadeInAndMoveBy(a.panel,93
,102,300,0)end end)_R("game/modules/envelope/EnvelopeFetchListPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"UIEffectUtil=require"ui.UIEffectUtil"EnvelopeFetchItem=_RM
"envelope.EnvelopeFetchItem"POSCONST_ENVELOPE_UP={x=-239,y=-65,w=478,h=198,yDiff=150}POSCONST_ENVELOPE_DOWN={x=0,y=-65,yDiff=
150}FrameRate=UIEffectUtil.FrameRate ARM_PATH="envelope/"ENVELOPE_OPEN_ARM="qianghongbaoTX_kaiqi"function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"or type(c.data)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.initData=c.data a.isPlayMotion=c.isPlayMotion a:initPanel()end _B(_M,"initPanel",4431)function initComp(a)local b=
a.initData a.envelopeBackPnl=a.panel:getUIByName"Panel_envelopeBack"a.envelopeUpImg=a.panel:getUIByName"Image_envelopeUp"a.
envelopeUpPnl=a.panel:getUIByName"Panel_envelopeUp"a.envelopeDownImg=a.panel:getUIByName"Image_envelopeDown"a.headPnl=a.panel
:getUIByName"Panel_head"a.nameLab=a.panel:getUIByName"Label_name"a.getNumLab=a.panel:getUIByName"Label_getNumber"a.goldLab=a.
panel:getUIByName"Label_gold"a.zeroGoldLab=a.panel:getUIByName"Label_zero"a.recordLV=a.panel:getUIByName"ListView_record"a.
confirmBtn=a.panel:getUIByName"Button_confirm"a.touchPnl=a.panel:getUIByName"Panel_touch"a.lGetListLab=a.panel:getUIByName
"Label_lGetList"g.util.addLabelStrokeHex(a.nameLab,"000000",1)a.confirmBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.
recordLVA=ListViewWithBaseCellAdapter:new()a.recordLVA:regUI(a.recordLV,EnvelopeFetchItem,100,0,1,478,0)a.recordLVA:
resetData(b.recv_list)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.nameLab:setText(
b.uname)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))a.getNumLab:setText(string.format(
"%d/%d",#b.recv_list,b.num))if b.gottenGold==0 then a.zeroGoldLab:setVisible(true)a.goldLab:setVisible(false)else a.
zeroGoldLab:setVisible(false)a.goldLab:setVisible(true)a.goldLab:setText(string.format(lang"envelope_2",b.gottenGold))end
local c=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b.utid,1,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.
TIPS_TYPE_NONE)a:addUserHead(c)if a.isPlayMotion then a.touchPnl:setTouchEnabled(true)a:playMotion()end end function
playMotion(a)AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)a.envelopeBackPnl:setScale(1)a.lGetListLab:setVisible(
true)a.confirmBtn:setVisible(true)a.touchPnl:setTouchEnabled(false)end _B(_M,"initMotion",6772)function playEnvelopeExtend(a,
b)local c=0 local d=15 local function e()c=c+1 if a.envelopeUpPnl then a.envelopeUpPnl:setSize(CCSizeMake(
POSCONST_ENVELOPE_UP.w,POSCONST_ENVELOPE_UP.h+POSCONST_ENVELOPE_UP.yDiff*c/d*2))a.envelopeUpPnl:setPosition(ccp(
POSCONST_ENVELOPE_UP.x,POSCONST_ENVELOPE_UP.y-POSCONST_ENVELOPE_UP.yDiff*c/d))a.envelopeUpImg:setPosition(ccp(
POSCONST_ENVELOPE_UP.w/2,POSCONST_ENVELOPE_UP.h/2-POSCONST_ENVELOPE_UP.yDiff+POSCONST_ENVELOPE_UP.yDiff*c/d*2))a.
envelopeDownImg:setPosition(ccp(POSCONST_ENVELOPE_DOWN.x,POSCONST_ENVELOPE_DOWN.y-POSCONST_ENVELOPE_UP.yDiff*c/d))end end a.
envelopeExtendTimer=g.timerManager:addTimer(1/20,e,b,d)end _B(_M,"createTabEvent",2445,"createTabSound",1819,"addUserHead",
2859,"addOpenArm",5197)function getName(a)return g.panelNameConst.envelopeFetchListPanel end _B(_M,"clear",995,"loadRes",1881
,"removeRes",1883)end)_R("game/modules/envelope/EnvelopeOpenPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)EnvelopeProxy=require("game.modules.envelope.EnvelopeProxy"):ins()UIEffectUtil=require(
"ui.UIEffectUtil")FrameRate=UIEffectUtil.FrameRate ARM_PATH1="envelope/"ENVELOPE_FLASH_ARM="qianghongbaoTX_changtai"
ENVELOPE_STAR_ARM="qianghongbaoTX_changtai_xing"ARM_PATH2="copy/"ENVELOPE_LOOP_ARM="zhandoushengliTX_hengfu_guang"function
ctor(self,options,data)super.ctor(self,options)self.initData=data self:initPanel()end function initPanel(self)self:loadRes()
self.panel=g.baseJsonUI:new("UI_envelope_get")self:addWidget(self.panel)self:initComp()self:setBlackBg()end function
initComp(self)local callback self.envelopeBackPnl=self.panel:getUIByName("Panel_envelopeBack")self.envelopeImg=self.panel:
getUIByName("Image_envelope")self:addFlashArm()self:addLoopArm()self:addStarArm()AudioEngine.playEffectByID(g.soundConst.
SOUND_RANKLIST_PRAISE)self.envelopeBackPnl:setScale(0.1)self.envelopeBackPnl:runAction(CCScaleTo:create(10/FrameRate,1))
callback=function()AudioEngine.playEffectByID(g.soundConst.SOUND_TX_ARM_ADVANCE_ICON)local cb=function(sender,eventType)if eventType==TOUCH_EVENT_ENDED then local initData=self.initData self:close()if initData then g.moduleManager.open(g.panelNameConst.envelopeFetchListPanel,{data=initData,isPlayMotion=true})end end end self.panel:addTouchEventListener(cb)end UIEffectUtil:
delayDoCallback(self.panel,10,callback)end function addFlashArm(self)self.flashArm=CCArmature:create(ENVELOPE_FLASH_ARM)local
temp=self.flashArm:getAnimation()temp:play(ENVELOPE_FLASH_ARM)self.envelopeImg:addNode(self.flashArm)self.flashArm:
setPosition(ccp(0,0))end function addStarArm(self)self.starArm=CCArmature:create(ENVELOPE_STAR_ARM)local temp=self.starArm:
getAnimation()temp:play(ENVELOPE_STAR_ARM)self.envelopeBackPnl:addNode(self.starArm)self.starArm:setPosition(ccp(0,0))end
function addLoopArm(self)self.loopArm=CCArmature:create(ENVELOPE_LOOP_ARM)local temp=self.loopArm:getAnimation()temp:play(
ENVELOPE_LOOP_ARM)self.envelopeBackPnl:addNode(self.loopArm)self.loopArm:setPosition(ccp(0,0))end function createTabEvent(
self)local tab={}return tab end function createTabSound(self)local tab={}return tab end function getName(self)return g.
panelNameConst.envelopeOpenPanel end function clear(self)self:removeRes()super.clear(self)end function loadRes(self)g.
assetManager:loadRes(string.format("%s%s",ARM_PATH1,ENVELOPE_FLASH_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH1
,ENVELOPE_STAR_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,ENVELOPE_LOOP_ARM))end function removeRes(self)g.
assetManager:removeRes(string.format("%s%s",ARM_PATH1,ENVELOPE_FLASH_ARM))g.assetManager:removeRes(string.format("%s%s",
ARM_PATH1,ENVELOPE_STAR_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,ENVELOPE_LOOP_ARM))end end end,true)_R(
"game/modules/envelope/EnvelopeProxy",function(...)module(...,_SC"BaseProxy",_PS)EnvelopeData=(g.mainData and g.mainData.
envelopeData)or(g.mainData_normal and g.mainData_normal.envelopeData)or{_bReachLimit=false,myGetReady=function()end,
parseOpenEnvelope=function()end}POOL_LENGTH_LIMIT=20 _B(_M,"ins",951)function ctor(a)super.ctor(a)EnvelopeData=(g.mainData
and g.mainData.envelopeData)or(g.mainData_normal and g.mainData_normal.envelopeData)or EnvelopeData if EnvelopeData and
EnvelopeData.myGetReady then EnvelopeData:myGetReady()end a.envelopePool={}end function essentialData(a)local ld=(g.mainData
and g.mainData.legionData)or(g.mainData_normal and g.mainData_normal.legionData)return ld and{ld}or{}end function
sendEnvelope(a,b,c,d)if d==""then g.alertSuspend:showAlert(lang("envelope_3"))return end if not g.stringUtil.utfStrCheck(d)
then g.alertSuspend:showAlert(lang("envelope_4"))return end d=g.stringUtil.chatStringFilter(d)g.network:sendMsg(g.netConst.
CS_ENVELOPE_SEND,function(c)a:onSendEnvelope(c,b)end,{b,c,d})end function openEnvelope(a,b,c)if EnvelopeData._bReachLimit
then g.alertSuspend:showAlert(lang("envelope_5"))else local d=a:getCachedData(b)if d then a:onOpenDataReady(d)else g.network:
sendMsg(g.netConst.CS_ENVELOPE_OPEN,function(c)a:onOpenEnvelope(c,b)end,{b,c})end end end function onSendEnvelope(a,b,c)if b
=="ok"then g.alertSuspend:showAlert(lang("envelope_6"))local d if c==1 then d=g.chatConst.CHAT_TAB_WORLD else d=g.chatConst.
CHAT_TAB_GUILD end g.moduleManager.close(g.panelNameConst.envelopeSendPanel)g.moduleManager.open(g.panelNameConst.chatPanel,{
channel=d})elseif b=="no_guild"then g.alertSuspend:showAlert(lang("envelope_7"))end end function onOpenEnvelope(a,b,c)if b.
gold_gotten==-2 then EnvelopeData._bReachLimit=true g.alertSuspend:showAlert(lang("envelope_8"))return elseif b.gold_gotten==
-3 then g.alertSuspend:showAlert(lang("envelope_9"))return elseif b.gold_gotten==-4 then g.alertSuspend:showAlert(lang(
"envelope_10"))return end local d=g.mainData.userdata if b.gold_gotten>0 then b.gottenGold=b.gold_gotten d:addGoldRecharge(b.
gottenGold)else local e local f=d.uid for h,i in ipairs(b.recv_list)do if i.uid==f then e=i.gold break end end if e then b.
gottenGold=e else b.gottenGold=0 end end local j=function(a,b)return a.gold>b.gold end table.sort(b.recv_list,j)a:
checkAndPutInPool(b,c)a:onOpenDataReady(b)end function onOpenDataReady(a,b)if b.gold_gotten>0 then g.moduleManager.open(g.
panelNameConst.envelopeOpenPanel,b)elseif b.gold_gotten==0 then g.moduleManager.open(g.panelNameConst.envelopeEmptyPanel,b)
elseif b.gold_gotten==-1 then g.moduleManager.open(g.panelNameConst.envelopeFetchListPanel,{data=b,isPlayMotion=false})end
end function checkAndPutInPool(a,b,c)if b.gold_gotten==0 or b.gold_gotten==-1 then if#b.recv_list==b.num then b.eId=c if#a.
envelopePool>=POOL_LENGTH_LIMIT then table.remove(a.envelopePool,1)end table.insert(a.envelopePool,b)end end end function
getCachedData(a,b)for c,d in ipairs(a.envelopePool)do if d.eId==b then return d end end return nil end end)_R(
"game/modules/envelope/EnvelopeSendPanel",function(...)module(...,_SU"BasePanel",_PS)EnvelopeProxy=_RM
"envelope.EnvelopeProxy"EditBox=_RU"EditBox"TabButtonList=_RU"TabButtonList"function ctor(a,b,c)super.ctor(a,b)a.initData=c a
.envelopeProxy=EnvelopeProxy:ins()a.envelopeProxy:checkDataAvialable(function()a:initPanel()end)end function initPanel(a)a.
panel=g.baseJsonUI:new("UI_envelope_send")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true,false,true)end function
initComp(a)a.worldBtn=a.panel:getUIByName("Button_worldChannel")a.guildBtn=a.panel:getUIByName("Button_guildChannel")a.
guildChannelBg=a.panel:getUIByName("Image_guildChannelBg")a.titleLab=a.panel:getUIByName("Label_title")a.chatBgImg=a.panel:
getUIByName("Image_chatBg")a.cancelBtn=a.panel:getUIByName("Button_cancel")a.sendBtn=a.panel:getUIByName("Button_send")a.
tabButton=TabButtonList:new()local b={}b[a.worldBtn]=function()AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)a.
channel=1 end b[a.guildBtn]=function()AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)a.channel=2 end a.tabButton:
setButtons(b)a.channel=1 a.tabButton:setDefaultSelect(a.worldBtn)if g.mainData.legionData:getGuildID()then a.guildBtn:
setTouchEnabled(true)else a.guildBtn:setTouchEnabled(false)g.util:shader(a.guildChannelBg,1,true)end a.cancelBtn:
enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.sendBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.
addLabelStrokeHex(a.titleLab,"4f2000",1)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initInputField()end function initInputField(a)local b=CCSizeMake(460,80)local c=CCSizeMake(b.width,b.height)a.inputField=
EditBox:new(c,nil,true)a.inputField:setText(lang("envelope_11"))a.inputField:setFont("FZY4JW—GB1-0.ttf",24)a.inputField:
setMaxLength(20)a.inputField:setAnchorPoint(CCPoint(0.5,0.5))a.inputField:setPosition(ccp(0,0))a.chatBgImg:addNode(a.
inputField)end function createTabEvent(a)local b={}b["Button_cancel"]=function()a:close()end b["Button_send"]=function()local
b=a.inputField:getText()a.envelopeProxy:sendEnvelope(a.channel,a.initData.id,b)end return b end function createTabSound(a)
local b={}b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_send"]=g.soundConst.SOUND_TX_UI_BUZHEN return b end
_B(_M,"setTouchPriorityForSelf",3735)function getName(a)return g.panelNameConst.envelopeSendPanel end _B(_M,"clear",221)end)
