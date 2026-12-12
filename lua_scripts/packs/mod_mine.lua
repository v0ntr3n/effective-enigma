local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/mine/EnMineProxy",function(...)module(...,seeall("lib.Class"),_PS)
MineProxy=_RM("mine.MineProxy"):ins()_B(_M,"ins",951)function jumpToMineByUid(a,b,c)MineProxy:getMineByUid(b,c)end end)_R(
"game/modules/mine/MineEnemyPanel",function(...)module(...,_SU"BasePanel",_PS)MineProxy=_RM("mine.MineProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"EditBox=_RU"EditBox"MineEnemyItem=_RM
"mine.component.MineEnemyItem"function ctor(a,b,c)super.ctor(a,b)a.initData=c MineProxy:getEnemyInfo(function()a:initPanel()
end)end function initPanel(a)a.panel=g.baseJsonUI:new("UI_mine_enemy")a:addWidget(a.panel)a:initComp()a:setBlackBg()end
function initComp(a)a.searchBtn=a.panel:getUIByName("Button_search")a.inputBgImg=a.panel:getUIByName("Image_inputBg")a.
searchBtn:enableTitleStroke(ccc3(0,0,0),1,true)local b=a.panel:getUIByName("ListView_enemy")b:setDirection(
SCROLLVIEW_DIR_VERTICAL)b:setTouchEnabled(true)b:setBounceEnabled(true)a.enemyLVA=ListViewWithBaseCellAdapter:new()a.enemyLVA
:regUI(b,MineEnemyItem,120,0,1,880,0)a.enemyLVA:resetData(MineProxy._mainData.enemyData)a:initInputBox()a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"initInputBox",6748)function createTabEvent(a)
local b={}b["Button_close"]=function()a:close()end b["Button_search"]=function()if g.mainData.userdata.search_name_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)return end local b=a.inputBox:
getText()local c=MineProxy:searchEnemy(b)if c~=false then a.enemyLVA:resetData(c)end end return b end _B(_M,"createTabSound",
3346)function getName(a)return g.panelNameConst.mineEnemyPanel end _B(_M,"setTouchPriorityForSelf",3735)function clear(a)if a
.enemyLVA then a.enemyLVA:dispose()end MineProxy._mainData.enemyData=nil super.clear(a)end end)_R(
"game/modules/mine/MineGuildSearchPanel",function(...)module(...,_SU"BasePanel",_PS)MineProxy=_RM("mine.MineProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"MineGuildSearchItem=_RM"mine.component.MineGuildSearchItem"
TabButtonList=_RU"TabButtonList"function ctor(a,b,c)super.ctor(a,b)if not MineProxy._tmpData or not MineProxy._tmpData.pos then a:abortCtor()return end a.initField=MineProxy._tmpData.pos[1]MineProxy:
getGuildMine(a.initField,function()a:initPanel()end)end function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_mine_guildSearchPanel")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true)end function initComp(a)a.field1Btn=a.panel
:getUIByName("Button_field1")a.field2Btn=a.panel:getUIByName("Button_field2")local b=a.panel:getUIByName("ListView_guildMine"
)b:setDirection(SCROLLVIEW_DIR_VERTICAL)b:setTouchEnabled(true)b:setBounceEnabled(true)a.guildMineLVA=
ListViewWithBaseCellAdapter:new()a.guildMineLVA:regUI(b,MineGuildSearchItem,77,0,1,500,0)a.tabButtons=TabButtonList:new()a.
tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a
.field1Btn:setTitleOffsetPosition(ccp(0,6))a.field2Btn:setTitleOffsetPosition(ccp(0,6))local c={}c[a.field1Btn]=function()a:
tabsBtnHandler(1)end c[a.field2Btn]=function()a:tabsBtnHandler(2)end a.fieldToBtn={a.field1Btn,a.field2Btn}a.tabButtons:
setAllDefaultSound()a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.fieldToBtn[a.initField])a:tabsBtnHandler(a.
initField)end function tabsBtnHandler(a,b)MineProxy:getGuildMine(b,function()a.guildMineLVA:resetData(MineProxy._tmpData.
guildMine[b])end)end function getName(a)return g.panelNameConst.mineGuildSearchPanel end function clear(a)MineProxy._tmpData.
guildMine={}if a.guildMineLVA then a.guildMineLVA:dispose()end super.clear(a)end end)_R("game/modules/mine/MinePropPanel",
function(...)module(...,_SU"BasePanel",_PS)MineProxy=_RM("mine.MineProxy"):ins()ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ProgressBarWithUI=_RU
"progressBar.ProgressBarWithUI"MINESTATE_CAPTURE=MineProxy.MINESTATE_CAPTURE MINESTATE_SETTLE=MineProxy.MINESTATE_SETTLE
MINESTATE_NONE=MineProxy.MINESTATE_NONE POSCONST={{x=-116,y=-50},{x=74,y=-50},{x=264,y=-50},}function ctor(a,b,c)super.ctor(a
,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.initData=c MineProxy._tmpData.pos[3]=c.position a:initPanel()a:setOutSideClose(true)end function initPanel(a)a.panel=g.
baseJsonUI:new("UI_mine_detailPanel")regNotification(g.noteConst.MINE_REFRESH_PROP_PANEL,function(a)a:refreshData(a.initData)
end,a)a:addWidget(a.panel)a:initComp()end function initComp(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a.
_resourcesUI)a._resourcesUI:regInfo()local b=a.initData local c=MineProxy._propConfigData[b.templateId]a.captureBtn=a.panel:
getUIByName("Button_capture")a.extendBtn=a.panel:getUIByName("Button_extend")a.endCaptureBtn=a.panel:getUIByName(
"Button_endCapture")a.headPnl=a.panel:getUIByName("Panel_head")a.mineName=a.panel:getUIByName("Label_title")a.outputLab=a.
panel:getUIByName("Label_output")a.guildBonusLab=a.panel:getUIByName("Label_guildBonus")a.expectTimeLab=a.panel:getUIByName(
"Label_expectTime")a.expectOutputLab=a.panel:getUIByName("Label_expectOutput")a.captureTimeLab=a.panel:getUIByName(
"Label_captureTime")a.settleLab=a.panel:getUIByName("Label_isSettle")a.ownerLab=a.panel:getUIByName("Label_owner")a.
captureCostLab=a.panel:getUIByName("Label_captureCost")a.extendCostLab=a.panel:getUIByName("Label_extendCost")a.timeProgress=
ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_captureTime"))a.FCPnl=a.panel:getUIByName("Panel_FC")a.ZDLLab=g.
baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)a.ZDLLab:setPosition(ccp(62,10))a.FCPnl:addChild(a.ZDLLab)a.bgImg=a.
panel:getUIByName("Image_bg")a.captureInfoPnl=a.panel:getUIByName("Panel_captureInfo")a.extendInfoPnl=a.panel:getUIByName(
"Panel_extendInfo")a.lb_backDes=a.panel:getUIByName("Label_back")g.util.addLabelStrokeHex(a.extendCostLab,"000000",1)g.util.
addLabelStrokeHex(a.captureCostLab,"000000",1)g.util.addLabelStrokeHex(a.mineName,"2d1a08",1)a.extendBtn:enableTitleStroke(
ccc3(0,0,0),1,true)a.endCaptureBtn:enableTitleStroke(ccc3(0,0,0),1,true)local d,e for f=1,3 do d=g.priceIconFactory:
createIconByTable(c.box[f],g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.
SOUND_UI_DIANJIBAOXIANG)d:setAnchorPoint(ccp(0.5,0.5))d:setBgVisible(false)a.bgImg:addChild(d)d:setPosition(ccp(POSCONST[f].x
,POSCONST[f].y))e=Label:create()e:setFontSize(18)e:setText(string.format(lang("mine_1"),c.default_time*f/3600))e:
setAnchorPoint(ccp(0.5,0.5))e:setPosition(ccp(36,0))g.util.addLabelStrokeHex(e,"000000",1)d:addChild(e)end a:refreshData(b)a.
panel:addEvent(a:createTabEvent(b))a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a,b)local c={
}c["Button_extend"]=function()MineProxy:extend(b)end c["Button_endCapture"]=function()local c=function()MineProxy:endCapture(
b)g.moduleManager.close(a:getName())end local d=string.format(lang("mine_2"))g.alertManager:showAlert(d,c,lang("mine_3"),nil)
end c["Button_capture"]=function()MineProxy:attack(b)end return c end _B(_M,"createTabSound",4378)function refreshData(a,b)
local c=MineProxy._propConfigData[b.templateId]if a.captureTimerA~=nil then a.captureTimerA:dispose()a.captureTimerA=nil end
a.mineName:setText(c.name)a.outputLab:setText(c.base_reward[1][3])if b.uid~=0 then local d,e=MineProxy:handleLessTime(b.
begin_time,c.default_time,c.final_protect_time,b.extend_num)if d==MINESTATE_NONE then a:setNoneProp(c)else local f local h if
b.guild_id~=0 then f=MineProxy:getGuildBonusData(b.guild_id)end if f then a.guildBonusLab:setText(string.format(lang("mine_4"
),MineProxy.guild_add[f.num]/100))else a.guildBonusLab:setText("")end if b.uid==g.mainData.userdata.uid then a.captureBtn:
setVisible(false)a.captureBtn:setTouchEnabled(false)a.extendBtn:setVisible(true)a.extendBtn:setTouchEnabled(true)a.
endCaptureBtn:setVisible(true)a.endCaptureBtn:setTouchEnabled(true)if b.extend_num>=c.longer_limit then a.extendInfoPnl:
setVisible(false)a.extendBtn:loadTextureNormal(string.format("%s%s%d.png",g.resPathConst.PublicSource,
"button/public_button_yanchang",1))g.util:shader(a.extendBtn,1,true)else local i=g.util.getCostByTimes(c.longer_cost,b.
extend_num)a.extendInfoPnl:setVisible(true)a.extendCostLab:setText(i)a.extendBtn:loadTextureNormal(string.format("%s%s%d.png"
,g.resPathConst.PublicSource,"button/public_button_yanchang",b.extend_num))end else a.captureBtn:setVisible(true)a.captureBtn
:setTouchEnabled(true)if next(c.capture_cost)==nil then a.captureInfoPnl:setVisible(false)a.captureBtn:loadTextureNormal(
string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_zhanling"))else a.captureInfoPnl:setVisible(true)a
.captureCostLab:setText(c.capture_cost[1][2])a.captureBtn:loadTextureNormal(string.format("%s%s.png",g.resPathConst.
PublicSource,"button/public_button_zhanlingyuanbao"))end a.extendBtn:setVisible(false)a.extendBtn:setTouchEnabled(false)a.
endCaptureBtn:setVisible(false)a.endCaptureBtn:setTouchEnabled(false)end local j=g.userHeadManager:failedGet(b.utid,60,60,b.
quality,b.dress_id)a:addUserHead(j)a.ownerLab:setText(b.uname)a.FCPnl:setVisible(true)a.ZDLLab:setText(b.fight_force)local k=
c.default_time*(1+b.extend_num)/3600 a.expectTimeLab:setText(string.format(lang("mine_1"),k))local l,m=MineProxy:
calcuRewardPerHour(c.base_reward[1][3],b.level)a.expectOutputLab:setText(math.floor(k*l*(1+b.bonus/10000)))a.lb_backDes:
setText(m)local n=function(b,c)local d=b-c a:captureTimerNormalHandler(d,b)return g.timeUtil:getTimeString(d)end a.
captureTimerA=LessTimeLabelAdapter:new()a.captureTimerA:regInfo(a.captureTimeLab,n,c.default_time*(b.extend_num+1),function()
a:refreshData(a.initData)end,nil)if e<0 then e=0 end a.captureTimerA:setLessTime(e)if d==MINESTATE_CAPTURE then a.settleLab:
setText("")elseif d==MINESTATE_SETTLE then a.settleLab:setText(lang("mine_5"))end end else a:setNoneProp(c)end end function
setNoneProp(a,b)local c=g.mainData.userdata a.guildBonusLab:setText("")a.ownerLab:setText(lang("mine_6"))a.FCPnl:setVisible(
false)local d=b.default_time/3600 a.expectTimeLab:setText(string.format(lang("mine_1"),d))local e,f=MineProxy:
calcuRewardPerHour(b.base_reward[1][3],c.level)a.expectOutputLab:setText(math.floor(d*e))a.lb_backDes:setText(f)a.
captureTimeLab:setText("00:00:00")a.settleLab:setText("")a.captureBtn:setVisible(true)a.captureBtn:setTouchEnabled(true)if
next(b.capture_cost)==nil then a.captureInfoPnl:setVisible(false)a.captureBtn:loadTextureNormal(string.format("%s%s.png",g.
resPathConst.PublicSource,"button/public_button_zhanling"))else a.captureInfoPnl:setVisible(true)a.captureCostLab:setText(b.
capture_cost[1][2])a.captureBtn:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,
"button/public_button_zhanlingyuanbao"))end a.extendBtn:setVisible(false)a.extendBtn:setTouchEnabled(false)a.endCaptureBtn:
setVisible(false)a.endCaptureBtn:setTouchEnabled(false)end function captureTimerNormalHandler(a,b,c)local d=a.initData local
e=MineProxy._propConfigData[d.templateId]a.timeProgress:setPercent(b/(e.default_time*3)*100)end _B(_M,"addUserHead",4299,
"removeUserHead",2258)function reOpen(a,b)a._resourcesUI:backShow()end function clear(a)removeNotification(g.noteConst.
MINE_REFRESH_PROP_PANEL,a)a._resourcesUI:dispose()MineProxy._tmpData.pos[3]=nil if a.captureTimerA~=nil then a.captureTimerA:
dispose()a.captureTimerA=nil end super.clear(a)end function getName(a)return g.panelNameConst.minePropPanel end end)_R(
"game/modules/mine/MineProxy",function()return function(...)module(...,seeall("core.BaseProxy"),package.seeall)FightProxy=
require("game.battle.fight.FightProxy"):ins()TemplateItem=require("game.struct.item.TemplateItem")CopyAccountDto=require(
"game.struct.copy.CopyAccountDto")BarrageProxy=require("game.modules.barrage.BarrageProxy"):ins()MineData=g.mainData.mineData
RES_CONST={ARM_PATH="mine/",HBS_MINE_ARM="hongbaoshiTX",HJ_MINE_ARM="huangjinkuangTX",ZS_MINE_ARM="zuanshikuangTX",
LANTERN_ARM="ziyuankuangTX_denglong",AURA_ARM="ziyuankuangTX_tishi"}FIELDNUMCONST=2 CAPTURENUMCONST=2 MAX_REPORT=50
MINESTATE_CAPTURE=1 MINESTATE_SETTLE=2 MINESTATE_NONE=3 function ins(self)_ins=_ins or self:new()return _ins;end function
essentialData(self)return{g.mainData.userdata,g.mainData.mineData}end function ctor(self,...)super.ctor(self)self.reportFull=
true self.b_inMine=false self._notReady=3 self._tmpData={}self._tmpData.guildMine={}self._tmpData.isQuickFindShow=false self.
_pageData={}self._mainData={}self._techData={}self.guild_add={}for i,v in ipairs(g.databaseManager.mineConfigReader:
getRowById(1).guild_add)do self.guild_add[v[1]]=v[2]end self._propConfigData={}self._pageConfigData={}self._timerManager={
page={},my={}}for i=1,FIELDNUMCONST do self._pageConfigData[i]={}self._pageData[i]={}self._pageConfigData[i].possibleMine={}
end for allIds__,allIds_v in ipairs(g.databaseManager.minePropReader:getAllIds())do self._propConfigData[allIds_v]=g.
databaseManager.minePropReader:getRowById(allIds_v)local tmpPropConfigData=self._propConfigData[allIds_v].be_area for area__,
area_v in ipairs(tmpPropConfigData)do table.insert(self._pageConfigData[area_v].possibleMine,allIds_v)end end for _,v in
pairs(g.databaseManager.mineTechReader:getAllIds())do local tmpData=g.databaseManager.mineTechReader:getRowById(v)self.
_techData[v]=clone(tmpData,true)end end function _myGetData(self,callback,field,page)if self._notReady==0 then callback()else
if page==0 then local ids=g.databaseManager.minePageReader:getIdsByConditionStr(string.format(
'field = "%d" and page_order = "%d"',field,1))g.network:sendMsg(g.netConst.CS_MINE_GET_MY_PAGE_INFO,function(ret)self:
onGetPageInfo(ret)for k,v in pairs(ret)do local tmpData=g.databaseManager.minePageReader:getRowById(k)self._tmpData.pos={
tmpData.field,tmpData.page_order,nil}end self:_myCheckDataAvailable(callback)end,{field,ids[1]})else local ids=g.
databaseManager.minePageReader:getIdsByConditionStr(string.format('field = "%d" and page_order = "%d"',field,page))g.network:
sendMsg(g.netConst.CS_MINE_GET_PAGE_INFO,function(ret)self:onGetPageInfo(ret)self._tmpData.pos={field,page,nil}self:
_myCheckDataAvailable(callback)end,{{ids[1]}})end g.network:sendMsg(g.netConst.CS_MINE_GET_SELF_INFO,function(ret)for k,v in
pairs(ret)do self._mainData[k]=v end local tmpTb={}for k,v in ipairs(self._mainData.selfInfo)do v.templateId=g.
databaseManager.minePageReader:getRowById(v.page).mine_ids[v.position]local tData=self._propConfigData[v.templateId]v.uid=g.
mainData.userdata.uid tmpTb[tData.capture_type]=v end for i=1,CAPTURENUMCONST do if tmpTb[i]==nil then tmpTb[i]={uid=0,page=0
,position=0,begin_time=0,extend_num=0}end end self._mainData.selfInfo=tmpTb if self._mainData.capture_time~=nil then self._tmpData.captureTime=self:getTotleCaptureTime()end self:_myCheckDataAvailable(callback)end,{})g.
network:sendMsg(g.netConst.CS_MINE_GET_TECHINFO,function(ret)self:onGetTechInfo(ret,function()self:_myCheckDataAvailable(
callback)end)end,{})end end function _myCheckDataAvailable(self,callback)self._notReady=self._notReady-1 if self._notReady==0
then self:addData()callback()end end function addData(self)g.network:regPushCallback(g.netConst.SC_MINE_REFRESH_MINE,function
(ret)self:onRefreshMine(ret)end)end function getTechInfo(self,cb)g.network:sendMsg(g.netConst.CS_MINE_GET_TECHINFO,function(
ret)self:onGetTechInfo(ret,cb)end,{})end function openTech(self,techId,cb)local tData=g.databaseManager.mineTechReader:
getRowById(techId)local cost=tData.cost if not g.spendManager:checkIsEnoughByFixTb(cost,true)then else g.network:sendMsg(g.
netConst.CS_MINE_OPEN_TECH,function(ret)self:onOpenTech(ret,techId,cost,cb)end,{techId})end end function getEnemyInfo(self,cb
)g.network:sendMsg(g.netConst.CS_MINE_GET_ENEMY_INFO,function(ret)self:onGetEnemyInfo(ret,cb)end,{})end function quickFind(
self,mineTid)g.network:sendMsg(g.netConst.CS_MINE_QUICK_SEARCH,function(ret)self:onQuickFind(ret)end,{self._tmpData.pos[1],
mineTid})end function leaveMine(self)g.network:sendMsg(g.netConst.CS_MINE_LEAVE_MINE,function(ret)self:onLeaveMine(ret)end,{}
)end function attack(self,data)local tData=g.databaseManager.minePropReader:getRowById(data.templateId)local isEmpty=false if
data.uid~=0 then local state,lessTime=self:handleLessTime(data.begin_time,tData.default_time,tData.final_protect_time,data.
extend_num)if state==MINESTATE_NONE then isEmpty=true end else isEmpty=true end if not g.spendManager:checkIsEnoughByFixTb(
tData.win_execution_cost,true)then return elseif tData.capture_type==2 and(not g.spendManager:checkIsEnoughByFixTb(tData.
capture_cost,true))then return else local myData=self._mainData.selfInfo[tData.capture_type]local tMyData,myState,myLessTime
if myData.templateId then tMyData=g.databaseManager.minePropReader:getRowById(myData.templateId)myState,myLessTime=self:
handleLessTime(myData.begin_time,tMyData.default_time,tMyData.final_protect_time,myData.extend_num)else myState=
MINESTATE_NONE end if myData.uid==g.mainData.userdata.uid and myState~=MINESTATE_NONE then if tData.capture_type==1 then g.
alertSuspend:showAlert(lang("mine_7"))return else g.alertSuspend:showAlert(lang("mine_8"))return end elseif isEmpty~=true
then print(tData.pvp_protect)if tData.pvp_protect==1 then g.alertSuspend:showAlert(lang("mine_9"))return end if self:
checkInProtectTime()then g.alertSuspend:showAlert(lang("translate_1125"))return end end end local oldData=clone(data)g.
network:sendMsg(g.netConst.CS_MINE_ATTACK,function(ret)self:onAttack(ret,oldData,isEmpty)end,{data.page,data.position,data.
uid})end function endCapture(self,data)g.network:sendMsg(g.netConst.CS_MINE_END_CAPTURE,function(ret)self:onEndCapture(ret)
end,{data.page,data.position})end function extend(self,data)local tData=g.databaseManager.minePropReader:getRowById(data.
templateId)local cost={}local t_goldCost=g.util.getCostByTimes(tData.longer_cost,data.extend_num)table.insert(cost,{2,
t_goldCost})table.insert(cost,tData.win_execution_cost[1])if data.extend_num==tData.longer_limit then g.alertSuspend:
showAlert(lang("mine_10"))elseif not g.spendManager:checkIsEnoughByFixTb(cost,true)then else g.network:sendMsg(g.netConst.
CS_MINE_EXTEND,function(ret)self:onExtend(ret,cost,tData.default_time)end,{data.page,data.position})end end function
getGuildMine(self,field,callback)if self._tmpData.guildMine[field]then callback()else g.network:sendMsg(g.netConst.
CS_MINE_GET_GUILDMINE,function(ret)self:onGetGuildMine(ret,field,callback)end,{field})end end function getMineByUid(self,uid,
cb)g.network:sendMsg(g.netConst.CS_MINE_GET_MINE_BY_UID,function(ret)self:onGetMineByUid(ret,cb)end,{uid})end function
onGetTechInfo(self,ret,cb)for k,v in pairs(ret)do self._mainData[k]=v end for k,v in ipairs(self._techData)do v.open=nil end
for k,v in ipairs(self._mainData.opened_tech or{})do if self._techData[v]then self._techData[v].open=1 end end self._mainData.opened_tech=nil self._tmpData.
captureTime=self:getTotleCaptureTime()sendNotification(g.noteConst.MINE_REFRESH_TECH_PANEL)if cb then cb()end end function
onOpenTech(self,ret,techId,cost,cb)g.spendManager:spendByFixTb(cost)self._techData[techId].open=1 sendNotification(g.
noteConst.MINE_REFRESH_TECH_PANEL)cb()local pop_info={}pop_info["name"]=lang("mine_11")pop_info["value"]=string.format(
"+%d%%",self._techData[techId].bonus/100)g.moduleManager.open(g.panelNameConst.mineTechPopPanel,pop_info)end function
onGetEnemyInfo(self,ret,cb)for k,v in pairs(ret)do v.templateId=g.databaseManager.minePageReader:getRowById(v.page).mine_ids[
v.position]end local sortFunc=function(a,b)if a.attack_num>b.attack_num then return true elseif a.attack_num==b.attack_num
then return a.update_time>b.update_time else return false end end table.sort(ret,sortFunc)self._mainData.enemyData=ret if cb
then cb()end end function onQuickFind(self,ret)if type(ret)=="table"and ret.ret=="ok"and type(ret.pageInfo)=="table"then local pageId for k,v in pairs(ret.pageInfo)do pageId=k
end local tmpData=g.databaseManager.minePageReader:getRowById(pageId)local fieldId=tmpData.field local pageOrder=tmpData.
page_order self:onJumpToPage(ret.pageInfo,fieldId,pageOrder)else g.alertSuspend:showAlert(lang("mine_12"))end end function
onLeaveMine(self,ret)self:refreshFinishTime()g.network:removePushCallback(g.netConst.SC_MINE_REFRESH_MINE)self:
checkRedPointAndNotice()self._notReady=3 self._tmpData={}self._tmpData.guildMine={}self._tmpData.isQuickFindShow=false self.
_pageData={}self._mainData={}self._timerManager={page={},my={}}for i=1,FIELDNUMCONST do self._pageData[i]={}end AudioEngine.
stopEffectByID(g.soundConst.SOUND_MINE_BACKGROUND)g.moduleManager.backScene()end function onAttack(self,ret,data,isEmpty)if
ret.ret=="ok"then data.fight_force=ret.fight_force local myData=g.mainData.userdata local startData={}startData.isEmpty=
isEmpty if isEmpty then self._tmpData.oppoInfo={name=lang("mine_13")}else self._tmpData.oppoInfo={uid=data.uid,name=data.
uname}startData.myInfo={name=myData.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.
heroFormationData:getFc(),htid=myData.utid}data.quality=data.quality or 1 startData.oppoInfo={name=data.uname,quality=data.
quality,fc=ret.fight_force,htid=data.utid}end self._tmpData.oppoInfo.fc=ret.fight_force BarrageProxy:showBarrageLayer(false)
FightProxy:decodeFightReport(ret.battleRecord)local tData=g.databaseManager.minePropReader:getRowById(data.templateId)local
jumpCondition=g.databaseManager.currentConfigReader:getRowById(1).mine_jump local fightBaseData={}if myData.vip>=
jumpCondition[3]or myData.level>=jumpCondition[2]then fightBaseData.isJump=true elseif myData.level<jumpCondition[1]then
fightBaseData.isJump=false else fightBaseData.isJump=true fightBaseData.jumpConditionStr=string.format(lang("mine_14"),
jumpCondition[2],jumpCondition[3])end FightProxy:setFightBaseData(fightBaseData)self._tmpData.battleCB=function(battleRes)
self:battleCB(battleRes,data,ret)end g.battleManager:creatFight(g.fightConst.COPY_MINE,startData)else if ret.ret==
"pvp_protect"then g.alertSuspend:showAlert(lang("mine_15"))elseif ret.ret=="fighting"then g.alertSuspend:showAlert(lang(
"mine_16"))elseif ret.ret=="defenderChg"then g.alertSuspend:showAlert(lang("mine_17"))elseif ret.ret=="lock"then g.
alertSuspend:showAlert(lang("mine_18"))elseif ret.ret=="protected"then g.alertSuspend:showAlert(lang("mine_19"))elseif ret.
ret=="time_protect"then g.alertSuspend:showAlert(lang("translate_1125"))end end end function battleCB(self,battleData,data,
ret)local battleRes=battleData.result local dto=CopyAccountDto:new()local myName=g.mainData.userdata.uname local myFC=g.
mainData.heroFormationData:getFc()dto.myInfo={name=myName,fc=myFC}dto.friendInfo=self._tmpData.oppoInfo dto.fightReportId=
battleData.data.brid dto.fightReport=ret.battleRecord if dto.friendInfo.uid then dto.isRobot=false dto.otherUid=dto.
friendInfo.uid else dto.isRobot=true end local cost={}local tData=g.databaseManager.minePropReader:getRowById(data.templateId
)local tmp_cost if battleRes==1 then tmp_cost=tData.win_execution_cost[1]else tmp_cost=tData.lose_execution_cost[1]end table.
insert(cost,tmp_cost)if tData.capture_type==2 then if battleRes==1 then tmp_cost=tData.capture_cost[1]else tmp_cost=tData.
lost_gold_cost[1]end table.insert(cost,tmp_cost)end g.spendManager:spendByFixTb(cost)local exp=tData.exp_reward[1]+tData.
exp_reward[2]*g.mainData.userdata.level g.mainData.heroFormationData:addExp2MajorHero(exp)dto.type=CopyAccountDto.TYPE_MINE
dto.resource={{999,0,exp}}dto.htid=g.mainData.userdata.utid if battleRes==1 then dto.backCb=function()AudioEngine.
playEffectByID(g.soundConst.SOUND_ENVELOPE_OPEN_FLASH)g.moduleManager.backScene()end g.moduleManager.open(g.panelNameConst.
copySuccessPanel,{dto=dto})elseif battleRes==0 then g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=dto})end end
function onSendResult(self,ret,data)if ret.ret=="ok"then elseif ret.ret=="lock"then g.alertSuspend:showAlert(lang("mine_18"))
elseif ret.ret=="timeout"then g.alertSuspend:showAlert(lang("mine_20"))end end function onEndCapture(self,ret)if ret.ret==
"ok"then g.alertSuspend:showAlert(lang("mine_21"),nil,1)elseif ret.ret=="lock"then g.alertSuspend:showAlert(lang("mine_18"))
else g.alertSuspend:showAlert(lang("mine_22"))end end function onExtend(self,ret,cost,extendTime)if ret.ret=="ok"then g.
alertSuspend:showAlert(string.format(lang("mine_23"),extendTime/3600),nil,1)g.spendManager:spendByFixTb(cost)elseif ret.ret==
"lock"then g.alertSuspend:showAlert(lang("mine_18"))else g.alertSuspend:showAlert(lang("mine_22"))end end function
onGetGuildMine(self,ret,field,callback)local guildData={}for k,v in pairs(ret)do table.insert(guildData,{page=tonumber(k),num
=v})end table.sort(guildData,function(var1,var2)if var1.num>var2.num then return true elseif var1.num<var2.num then return
false else return var1.page<var2.page end end)self._tmpData.guildMine[field]=guildData callback()end function onGetMineByUid(
self,ret,cb)local pageData=ret[1]local isJump if not pageData then isJump=false g.alertSuspend:showAlert(lang("mine_24"))else
isJump=true local tData=g.databaseManager.minePageReader:getRowById(pageData.page)if self.b_inMine then self:jumpToPage(tData
.field,tData.page_order)else g.moduleManager.open(g.sceneNameConst.mineScene,{field=tData.field,page=tData.page_order},true)
end end if cb then cb(isJump)end end function onRefreshMine(self,ret)local myMineRet=ret myMineRet.page=tonumber(myMineRet.
page)local tmpData=g.databaseManager.minePageReader:getRowById(ret.page)local fieldId=tmpData.field local pageOrder=tmpData.
page_order local tmpPageData=self._pageData[fieldId][pageOrder]if tmpPageData~=nil then for k,v in pairs(ret)do tmpPageData[
ret.position][k]=v end if self._tmpData.pos[1]==fieldId and self._tmpData.pos[2]==pageOrder then self._tmpData.isTouchJump=
true sendNotification(g.noteConst.MINE_REFRESH_PAGE,{notChgField=false,data=tmpPageData})self._tmpData.isTouchJump=false if
ret.position==self._tmpData.pos[3]then sendNotification(g.noteConst.MINE_REFRESH_PROP_PANEL)end end end local templateId=g.
databaseManager.minePageReader:getRowById(myMineRet.page).mine_ids[myMineRet.position]local tData=g.databaseManager.
minePropReader:getRowById(templateId)if myMineRet.uid==g.mainData.userdata.uid then local tmp_info=self._mainData.selfInfo[
tData.capture_type]for k,v in pairs(myMineRet)do tmp_info[k]=v end tmp_info.templateId=templateId if self._mainData.capture_time~=nil then self._tmpData.captureTime=self:getTotleCaptureTime()end sendNotification(g.
noteConst.MINE_REFRESH_MY_MINE,tData.capture_type)else for selfInfo_k,selfInfo_v in ipairs(self._mainData.selfInfo or{})do if
selfInfo_v.page==myMineRet.page and selfInfo_v.position==myMineRet.position then for k,v in pairs(myMineRet)do selfInfo_v[k]=
v end selfInfo_v.templateId=templateId if self._mainData.capture_time~=nil then self._tmpData.captureTime=self:getTotleCaptureTime()end sendNotification(g.noteConst.MINE_REFRESH_MY_MINE,selfInfo_k)break end end end end
function sendGetAllReport(self,cb)g.network:sendMsg(g.netConst.CS_MINE_GET_ALL_REPORT,function(ret)self:onGetAllReport(ret,cb
)end,{})end function onGetAllReport(self,ret,cb)if#ret<MAX_REPORT then self.reportFull=true else self.reportFull=false end
self._reportData=ret cb()end function refreshReport(self)if self.isRefreshLock or self.reportFull then return end self.
isRefreshLock=true local id=self._reportData[#self._reportData].id g.network:sendMsg(g.netConst.CS_MINE_GET_ALL_REPORT,
function(ret)self:onRefreshReport(ret)end,{id})end function onRefreshReport(self,ret)if#ret<MAX_REPORT then self.reportFull=
true end for k,v in ipairs(ret)do table.insert(self._reportData,v)end sendNotification(g.noteConst.MINE_REFRESH_REPORT_PANEL)
self.isRefreshLock=false end function searchEnemy(self,text)if text==""then g.alertSuspend:showAlert(lang("mine_25"))return
false end for k,v in ipairs(self._mainData.enemyData)do if text==v.uname then local tb={}tb[1]=v return tb end end g.
alertSuspend:showAlert(lang("mine_26"))return false end function onGetPageInfo(self,ret)for retK,retV in pairs(ret)do local
tmpData=g.databaseManager.minePageReader:getRowById(retK)local fieldId=tmpData.field local pageId=tmpData.page_order if self.
_pageConfigData[fieldId][pageId]==nil then local ids=g.databaseManager.minePageReader:getIdsByConditionStr(string.format(
'field = "%d" and page_order = "%d"',fieldId,pageId))self._pageConfigData[fieldId][pageId]=g.databaseManager.minePageReader:
getRowById(ids[1])end local tmpConfigData=self._pageConfigData[fieldId][pageId]local tmpPageData={}for k,v in pairs(
tmpConfigData)do tmpPageData[k]=v end for retV__,retV_v in ipairs(retV)do tmpPageData[retV_v.position]=retV_v tmpPageData[
retV_v.position].templateId=tmpConfigData.mine_ids[retV_v.position]end for i=1,#(tmpConfigData.mine_ids)do if tmpPageData[i]
==nil then local tmpMineData={page=tonumber(retK),position=i,uid=0,guild_id=0,guild="",extend_num=0,bonus=0,begin_time=0,
templateId=tmpConfigData.mine_ids[i]}tmpPageData[i]=tmpMineData end end self._pageData[fieldId][pageId]=tmpPageData end end
function jumpToPage(self,fieldId,pageId,cb,isTouchJump)if isTouchJump==true then self._tmpData.isTouchJump=true else self.
_tmpData.isTouchJump=false end local pos=self._tmpData.pos if fieldId==pos[1]and pageId==pos[2]then if cb then cb()end return
end local ids=g.databaseManager.minePageReader:getIdsByConditionStr(string.format('field = "%d" and page_order = "%d"',
fieldId,pageId))if self._pageData[fieldId][pageId]==nil then g.network:sendMsg(g.netConst.CS_MINE_GET_PAGE_INFO,function(ret)
self:onJumpToPage(ret,fieldId,pageId,cb)end,{{ids[1]}})else self:moveToPage(fieldId,pageId,cb)end end function onJumpToPage(
self,ret,fieldId,pageId,cb)self:onGetPageInfo(ret)self:moveToPage(fieldId,pageId,cb)end function moveToPage(self,fieldId,
pageId,cb)local notChgField=true if fieldId~=self._tmpData.pos[1]then notChgField=false end self._tmpData.pos={fieldId,pageId
,nil}local pageData=self._pageData[fieldId][pageId]sendNotification(g.noteConst.MINE_REMOVE_FIND_COMP)sendNotification(g.
noteConst.MINE_REFRESH_PAGE,{notChgField=notChgField,data=pageData})self._tmpData.isTouchJump=false if cb then cb()end end
function jumpToAndOpenMine(self,data)local configData=g.databaseManager.minePageReader:getRowById(data.page)local fieldId,
pageId=configData.field,configData.page_order local cb=function()g.moduleManager.open(g.panelNameConst.minePropPanel,self.
_pageData[fieldId][pageId][data.position])end jumpToPage(self,fieldId,pageId,cb)end function handleLessTime(self,time,
default_time,final_protect_time,extend_num)local endTime1=time+default_time*(extend_num+1)local endTime2=endTime1+
final_protect_time local nowTime=g.timeManager:getServerTime()if nowTime<endTime1 then return MINESTATE_CAPTURE,(endTime1-
nowTime)elseif nowTime>=endTime1 and nowTime<endTime2 then return MINESTATE_SETTLE,(endTime2-nowTime)else return
MINESTATE_NONE,0 end end function getTotleCaptureTime(self)local time=tonumber(self._mainData.capture_time)or 0 local nowTs=g.timeManager:getServerTime()for k,v in ipairs(self._mainData.selfInfo or{})do if v.uid==g.mainData.userdata.uid and(tonumber(v.begin_time)or 0)>0 then local elapsed=nowTs-v.begin_time if elapsed>0 then local tData=v.templateId and self._propConfigData and self._propConfigData[v.templateId]or nil local maxDur=((tData and tData.default_time)or 28800)*((v.extend_num or 0)+1)if elapsed>maxDur then elapsed=maxDur end time=time+elapsed end end end return time end function checkRedPointAndNotice(self)local t_data=self._mainData.selfInfo[1]local t_b=1 if t_data.uid==g.
mainData.userdata.uid then local tData=self._propConfigData[t_data.templateId]local state,lessTime=self:handleLessTime(t_data
.begin_time,tData.default_time,tData.final_protect_time,t_data.extend_num)if state==MINESTATE_NONE then t_b=true else t_b=
false end else t_b=true end MineData:setRedPoint(t_b)MineData:setMineNotice(t_b)end function getPageGuildInfo(self,pageInfo)
local guildCount={}local bonusGuild={}for i=1,#pageInfo do local data=pageInfo[i]local tData=self._propConfigData[data.
templateId]local state,lessTime=self:handleLessTime(data.begin_time,tData.default_time,tData.final_protect_time,data.
extend_num)if state~=MINESTATE_NONE then if data.guild_id~=0 then if guildCount[data.guild_id]then guildCount[data.guild_id].
num=guildCount[data.guild_id].num+1 else guildCount[data.guild_id]={num=1,guild_icon=data.guild_icon,guild=data.guild}end end
end end for k,v in pairs(guildCount)do if v.num>2 then v.guild_id=k table.insert(bonusGuild,v)end end local sortFunc=function
(a,b)return a.num>b.num end table.sort(bonusGuild,sortFunc)return bonusGuild end function calcuRewardPerHour(self,reward,
level)local multi,str=self:getActMultiple()return reward*1000/24*multi,str or""end function getActMultiple(self)local tMulti=
1 local tBonus=0 local actNum=0 local multi=1 local str if g.mainData.activityBackData:isBackOpen()then tMulti=g.mainData.
activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_3)actNum=actNum+1 str=string.format(lang(
"translate_1331"),tMulti)end if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MINE)then if tMulti<2 then tMulti=2 end
actNum=actNum+1 str=string.format(lang("translate_1334"),tMulti)end multi=multi+tMulti-1 if g.mainData.activityData:
isOpenByActId(g.activityConst.ACTIVITY_204)then tBonus=g.databaseManager.activityMergeReader:getRowById(g.activityConst.
ACTIVITY_204).rate/10000 multi=multi+tBonus actNum=actNum+1 str=string.format(lang("translate_1335"),tBonus+1)end multi=multi
+g.mainData.halidomData:getSystemAttr(1)/10000 if actNum==1 then return multi,str else return multi end end function
getGuildBonusData(self,guild_id)for k,v in ipairs(self._tmpData.bonusGuild)do if v.guild_id==guild_id then return v end end
end function getMyPageByField(self,field)local myData=self._mainData.selfInfo[field]local tMyData,myState,myLessTime if
myData.templateId then tMyData=g.databaseManager.minePropReader:getRowById(myData.templateId)myState,myLessTime=self:
handleLessTime(myData.begin_time,tMyData.default_time,tMyData.final_protect_time,myData.extend_num)else myState=
MINESTATE_NONE end if myData.uid==g.mainData.userdata.uid and myState~=MINESTATE_NONE then local tmpData=g.databaseManager.
minePageReader:getRowById(myData.page)return tmpData.page_order else return 0 end end function checkInProtectTime(self)local
now=g.timeManager:getServerTime()local passSec=now-g.timeUtil:getToday0AmTimeStamp(now)local protectTime=g.databaseManager.
mineConfigReader:getRowById(1).protect_time local isProtect=false for k,v in ipairs(protectTime)do if g.timeUtil:
getSecondByStr(tostring(v[1]))<=passSec and passSec<=g.timeUtil:getSecondByStr(tostring(v[2]))then isProtect=true break end
end return isProtect end function refreshFinishTime(self)local data=self._mainData.selfInfo[1]if data and data.uid==g.
mainData.userdata.uid then local tData=self._propConfigData[data.templateId]MineData.finishTime[1]=MineData:
calMineFinishTime(data.begin_time,data.extend_num,tData.default_time,tData.final_protect_time)else MineData.finishTime[1]=0
end local data=self._mainData.selfInfo[2]if data and data.uid==g.mainData.userdata.uid then local tData=self._propConfigData[
data.templateId]MineData.finishTime[2]=MineData:calMineFinishTime(data.begin_time,data.extend_num,tData.default_time,tData.
final_protect_time)else MineData.finishTime[2]=0 end end function getMineFinishTime(self)if self.b_inMine then self:
refreshFinishTime()end return MineData:getMineFinishTime()end end end,true)_R("game/modules/mine/MineReportPanel",function(
...)module(...,_SU"BasePanel",_PS)MineProxy=_RM("mine.MineProxy"):ins()ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"MineReportItem=_RM"mine.component.MineReportItem"UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b
,c)super.ctor(a,b)a.initData=c MineProxy:sendGetAllReport(function()a:initPanel()end)end function initPanel(a)a.panel=g.
baseJsonUI:new("UI_mine_reportPanel")a:addWidget(a.panel)regNotification(g.noteConst.MINE_REFRESH_REPORT_PANEL,a.
onRefreshReport,a)a:initComp()a:setOutSideClose(true)end function initComp(a)local b=a.panel:getUIByName("ListView_report")b:
setBounceEnabled(true)a.reportLVA=ListViewWithBaseCellAdapter:new()a.reportLVA:regUI(b,MineReportItem,160,10,1,755,0)local c=
function(a,b)if b==SCROLLVIEW_EVENT_BOUNCE_BOTTOM then MineProxy:refreshReport()end end a.reportLVA:regScorllViewEventCb(c)a:
onRefreshReport()end function onRefreshReport(a)a.reportLVA:resetData(MineProxy._reportData)end function getName(a)return g.
panelNameConst.mineReportPanel end function clear(a)removeNotification(g.noteConst.MINE_REFRESH_REPORT_PANEL,a)if a.reportLVA
then a.reportLVA:dispose()end super.clear(a)end end)_R("game/modules/mine/MineScene",function(...)module(...,_SU"BaseScene",
_PS)MineProxy=_RM("mine.MineProxy"):ins()ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ScrollViewAdapter=_RU
"ScrollViewAdapter"BroadcastView=_RM"main.broadcast.BroadcastView"PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"TabButtonList=_RU"TabButtonList"EditBox=_RU"EditBox"MineGuildBonusItem=_RM
"mine.component.MineGuildBonusItem"MinePageMineItem=_RM"mine.component.MinePageMineItem"MineMyMineItem=_RM
"mine.component.MineMyMineItem"MineIconItem=_RM"mine.component.MineIconItem"BarrageProxy=_RM("barrage.BarrageProxy"):ins()
Counter=_RS"counter.Counter"UIEffectUtil=_RU"UIEffectUtil"RichTextConst=g.richTextConst MAP_SIZE={1532,1036}GUILD_COMP_SIZE={
300,100}MINEPOSCONST={{x=662,y=444},{x=468,y=548},{x=416,y=316},{x=864,y=340},{x=884,y=562},{x=684,y=662},{x=222,y=418},{x=
616,y=214},{x=1080,y=456},}FINDCOMPCONST={panel={x=800,y=80},btn={y=10,w=80,h=80,gap=10}}GUILDINFOPOSCONST={{x=550,y=5},{x=
550,y=-18}}MYMINECONST={x=105,y=510,w=90,h=80,gap=10}RESBARCONST={x=40,y=350}FIELDNUMCONST=MineProxy.FIELDNUMCONST
CAPTURENUMCONST=MineProxy.CAPTURENUMCONST RES_CONST=MineProxy.RES_CONST function ctor(a,b)super.ctor(a,options)a.initData=b
or{field=1,page=0}a.counter=Counter:new()a.counter:init(2,function()a:setDataToUI()end)local c=function()MineProxy:
_myGetData(function()a.counter:getReady()end,a.initData.field,a.initData.page)end MineProxy:checkDataAvialable(c)end _B(_M,
"initUI",3295)function initComp(a)a.pageMines={}a.myMines={}a.fieldBtnsList=TabButtonList:new()a.fieldBtnsList:
setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}a.
fieldBtns={}for c=1,FIELDNUMCONST do a.fieldBtns[c]=a.uiPanel:getUIByName(string.format("Button_field%d",c))a.fieldBtns[c]:
setTitleOffsetPosition(ccp(0,0))b[a.fieldBtns[c]]=function()a:fieldTabsHandler(c)end end a.fieldBtnsList:setButtons(b)a.
fieldBtnsList:setAllDefaultSound()a.leftBtn=a.uiPanel:getUIByName("Button_left")a.rightBtn=a.uiPanel:getUIByName(
"Button_right")a.barrageBtn=a.uiPanel:getUIByName("Button_barrage")a.enemyBtn=a.uiPanel:getUIByName("Button_enemy")a.enemyRP=
a.uiPanel:getUIByName("Image_enemyRedP")a.techRP=a.uiPanel:getUIByName("Image_techRedP")a.barrageBtn:setTouchEnabled(false)a.
pageLV=a.uiPanel:getUIByName("ListView_page")a.topPnl=a.uiPanel:getUIByName("Panel_top")a.bottomPnl=a.uiPanel:getUIByName(
"Panel_bottom")a.execCompImg=a.uiPanel:getUIByName("Image_executionBg")a.execLab=a.uiPanel:getUIByName("Label_execution")a.
guildCompImg=a.uiPanel:getUIByName("Image_guildComp")a.guildCompPnl=a.uiPanel:getUIByName("Panel_guildComp")a.
guildCompClipPnl=a.uiPanel:getUIByName("Panel_guildCompClip")a.guildTipsImg=a.uiPanel:getUIByName("Image_guildTips")a.
bonusGuildLV=a.uiPanel:getUIByName("ListView_bonusGuild")a.guildCompBtn=a.uiPanel:getUIByName("Button_guildComp")a.
formationBtn=a.uiPanel:getUIByName("Button_formation")a:initQJComp()a.firstPBtn:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true
)a.lastPBtn:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)a.jumpBtn:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)for d=1,9
do a.pageMines[d]=MinePageMineItem:new()a.pageMines[d]:setPosition(ccp(MINEPOSCONST[d].x,MINEPOSCONST[d].y))a.mapPanel:
addChild(a.pageMines[d])a.pageMines[d]:setVisible(false)end a.bonusGuildLV:setBounceEnabled(false)a.bonusGuildLVA=
ListViewWithBaseCellAdapter:new()a.bonusGuildLVA:regUI(a.bonusGuildLV,MineGuildBonusItem,GUILD_COMP_SIZE[2],0,1,
GUILD_COMP_SIZE[1],0)a.pageLV:setBounceEnabled(false)a.pageNavigator=PageNavigator:new()a.pageNavigator:regUI(a.uiPanel:
getUIByName("Button_leftPage"),a.uiPanel:getUIByName("Button_rightPage"),nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)local e=
MYMINECONST local f=CAPTURENUMCONST*e.w+(CAPTURENUMCONST-1)*e.gap for h=1,CAPTURENUMCONST do a.myMines[h]=MineMyMineItem:new(
)a.myMines[h]:setPosition(ccp(e.x-f/2+(h-1)*(e.w+e.gap),e.y-e.h/2))a.uiPanel:addChild(a.myMines[h])end a.uiPanel:addEvent(a:
createTabEvent())a.uiPanel:addTouchBeginSoundMap(a:createTabSound())AudioEngine.playEffectByID(g.soundConst.
SOUND_MINE_BACKGROUND)end function setDataToUI(a)local b=function()if not tolua.isnull(a.barrageBtn)then a.barrageBtn:
setTouchEnabled(true)end end BarrageProxy:enterRoom(1,b)UIEffectUtil:playFloat(a.leftBtn,ccp(12,0),ccp(-12,0),1)UIEffectUtil:
playFloat(a.rightBtn,ccp(-12,0),ccp(12,0),1)a.pageLVA=ListViewWithPageNavigatorAdapter:new()a.pageLVA:regInfo(a.pageLV,a.
pageNavigator,6,MineIconItem,100,0)a.pageLVA:resetMoveTime(0.3)a.pageLVA:setTouchEndSmoothMove(true)a.broadcastView=
BroadcastView:new({scene=g.sceneNameConst.mineScene})a.broadcastView:setPosition(ccp(218,475))a.broadcastView:setVisible(not
g.SDKUtil.getAppleReviewState())a.uiPanel:addChild(a.broadcastView)a:refreshExecComp()a:onNewEnemyAppear()local c=MineProxy.
_tmpData.pos a:onRefreshPage({data={notChgField=false,data=MineProxy._pageData[c[1]][c[2]]}})a:onTechChg()for d=1,2 do a.
myMines[d]:setData(MineProxy._mainData.selfInfo[d])end a:regNote()a.counter=nil a:_startMotion()MineProxy.b_inMine=true a:
sceneReady()end function _startMotion(a)a:setTouchEnabled(false)local function b()a:setTouchEnabled(true)end g.motionManager:
showItemsByStep(a.pageLVA:getShowAllCell(),b,1/60)end function initQJComp(a)a.firstPBtn=a.uiPanel:getUIByName(
"Button_firstPage")a.lastPBtn=a.uiPanel:getUIByName("Button_lastPage")a.jumpBtn=a.uiPanel:getUIByName("Button_jump")a.
inputPageImg=a.uiPanel:getUIByName("Image_inputPage")local b=CCSizeMake(80,50)local c=CCSizeMake(b.width,b.height)a.inputPage
=EditBox:new(c,nil,true)a.inputPage:setText("")a.inputPage:setFont("FZY4JW—GB1-0.ttf",24)a.inputPage:setMaxLength(3)a.
inputPage:setAnchorPoint(CCPoint(0.5,0.5))a.inputPage:setPosition(ccp(0,0))a.inputPageImg:addNode(a.inputPage)a.inputPage:
setTouchPriority(a:getTouchPriority()-1)end function createTabEvent(a)local b={}b["Button_close"]=function()MineProxy:
leaveMine()end b["Button_enemy"]=function()g.mainData.mineData.bNewEnemy=false g.moduleManager.open(g.panelNameConst.
mineEnemyPanel)end b["Button_guildSearch"]=function()g.moduleManager.open(g.panelNameConst.mineGuildSearchPanel)end b[
"Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,g.databaseManager.mineConfigReader:
getRowById(1).explain_id)end b["Button_find"]=function()a:quickFindHandler()end b["Button_tech"]=function()g.moduleManager.
open(g.panelNameConst.mineTechPanel)end b["Button_report"]=function()g.moduleManager.open(g.panelNameConst.mineReportPanel)
end b["Button_barrage"]=function()g.moduleManager.open(g.panelNameConst.barragePanel)end b["Button_guildComp"]=function()
local b if a.guildCompState==1 then b=2 else b=1 end a:setGuildCompState(b)end b["Button_left"]=function()local a=MineProxy.
_tmpData.pos MineProxy:jumpToPage(a[1],a[2]-1)end b["Button_right"]=function()local a=MineProxy._tmpData.pos MineProxy:
jumpToPage(a[1],a[2]+1)end b["Button_formation"]=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b[
"Button_firstPage"]=function()local a=MineProxy._tmpData.pos MineProxy:jumpToPage(a[1],1)end b["Button_lastPage"]=function()
local a=MineProxy._tmpData.pos local b=g.databaseManager.minePageReader:getIdsByConditionStr(string.format('field = "%d"',a[1
]))local c=#b MineProxy:jumpToPage(a[1],c)end b["Button_jump"]=function()local b=MineProxy._tmpData.pos local c=tonumber(a.
inputPage:getText())local d=g.databaseManager.minePageReader:getIdsByConditionStr(string.format('field = "%d"',b[1]))local e=
#d if c then if c<1 then c=1 end if c>e then c=e end MineProxy:jumpToPage(b[1],c)else g.alertSuspend:showAlert(lang(
"translate_961"))end a.inputPage:setText("")end return b end function createTabSound(a)local b={}b["Button_close"]=g.
soundConst.SOUND_UI_NORMAL_BACK b["Button_enemy"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_guildSearch"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_find"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_tech"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_report"]=g.soundConst.SOUND_TASK b[
"Button_barrage"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_guildComp"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_left"
]=g.soundConst.SOUND_CHANGE_PAGE_BTN b["Button_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN b["Button_firstPage"]=g.soundConst.
SOUND_CHANGE_PAGE_BTN b["Button_lastPage"]=g.soundConst.SOUND_CHANGE_PAGE_BTN b["Button_jump"]=g.soundConst.
SOUND_CHANGE_PAGE_BTN return b end function addSlidePanelScript(a)local b=nil local c=nil local function d(a,d)if d==
TOUCH_EVENT_BEGAN then b=TOUCH_EVENT_BEGAN local e=tolua.cast(a:getTouchStartPos(),"CCPoint")c=e.x elseif d==
TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED elseif d==TOUCH_EVENT_ENDED then if b==TOUCH_EVENT_MOVED then local f=tolua.cast(a
:getTouchEndPos(),"CCPoint")local g=f.x-c if g<-50 then local h=MineProxy._tmpData.pos MineProxy:jumpToPage(h[1],h[2]+1)
elseif g>50 then local i=MineProxy._tmpData.pos MineProxy:jumpToPage(i[1],i[2]-1)end end b=nil c=nil else if b==
TOUCH_EVENT_MOVED then local j=tolua.cast(a:getTouchEndPos(),"CCPoint")local k=j.x-c if k<-50 then local l=MineProxy._tmpData
.pos MineProxy:jumpToPage(l[1],l[2]+1)elseif k>50 then local m=MineProxy._tmpData.pos MineProxy:jumpToPage(m[1],m[2]-1)end
end b=nil c=nil end end a.slidePnl:setTouchEnabled(false)end function fieldTabsHandler(a,b)local c=MineProxy:
getMyPageByField(b)if c==0 then c=1 end MineProxy:jumpToPage(b,c)end function quickFindHandler(a)if MineProxy._tmpData.
isQuickFindShow==false then a.findComps={}a.findComps.item={}local b=MineProxy._pageConfigData[MineProxy._tmpData.pos[1]].
possibleMine local c=#b local d=FINDCOMPCONST.panel local e=FINDCOMPCONST.btn a.findComps.closeBg=Layout:create()a.findComps.
closeBg:setSize(g.config.designSize);a.findComps.closeBg:setTouchEnabled(true)a.findComps.closeBg:addTouchEventListener(
function(b,c)if c==TOUCH_EVENT_ENDED then a:onRemoveFindComp()end end)a.uiPanel:addChild(a.findComps.closeBg)g.util:
adapterNodePosition(a.findComps.closeBg,false)local f=ImageView:create()f:loadTexture(string.format(
"%sbg/public_bg_qipaotanchu.png",g.resPathConst.PublicSource))f:setScale9Enabled(true)f:setCapInsets(CCRect(40,15,2,2))f:
setAnchorPoint(ccp(1,0))f:setPosition(ccp(d.x,d.y))f:setSize(CCSize(c*e.w+(c+1)*e.gap,e.h+2*e.gap))f:
ignoreContentAdaptWithSize(false)f:setTouchEnabled(true)a.findComps.bg=f a.findComps.closeBg:addChild(f)for h=1,c do local i=
ImageView:create()local j=MineProxy._propConfigData[b[h]]i:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,j.icon))i
:setPosition(ccp(-(e.gap+(e.w+e.gap)*(j.search_weight-0.5)),e.y+e.gap+e.h/2))i:setSize(CCSize(e.w,e.h))i:
ignoreContentAdaptWithSize(false)i:setTouchEnabled(true)i:addTouchEventListener(function(a,c)if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif c==TOUCH_EVENT_ENDED then MineProxy:quickFind(b[h])end end
)a.findComps.bg:addChild(i)a.findComps.item[h]=i end MineProxy._tmpData.isQuickFindShow=true else a:onRemoveFindComp()end end
function getName(a)return g.sceneNameConst.mineScene end function onRefreshPage(a,b)local c=b.data.data local d=b.data.
notChgField a:refreshGuildComp(c)local e=g.databaseManager.minePageReader:getIdsByConditionStr(string.format('field = "%d"',c
.field))local f=#e for h=1,9 do a.pageMines[h]:setData(c[h])a.pageMines[h]:setVisible(true)end if c.page_order==1 then a.
leftBtn:setVisible(false)a.leftBtn:setTouchEnabled(false)a.rightBtn:setVisible(true)a.rightBtn:setTouchEnabled(true)elseif c.
page_order==f then a.leftBtn:setVisible(true)a.leftBtn:setTouchEnabled(true)a.rightBtn:setVisible(false)a.rightBtn:
setTouchEnabled(false)else a.leftBtn:setVisible(true)a.leftBtn:setTouchEnabled(true)a.rightBtn:setVisible(true)a.rightBtn:
setTouchEnabled(true)end if d~=true then local i=g.databaseManager.minePageReader:getIdsByConditionStr(string.format(
'field = "%d"',c.field))a.pageLVA:refreshData(i)a.pageNavigator:regPageInfo(#i-5,6)a.fieldBtnsList:setDefaultSelect(a.
fieldBtns[MineProxy._tmpData.pos[1]])end if MineProxy._tmpData.isTouchJump~=true then a.pageLVA:resetPage(c.page_order+5)a.
pageLVA:selectedIndex(c.page_order,false)end end function onRemoveFindComp(a)if MineProxy._tmpData.isQuickFindShow==true then
a.findComps.closeBg:removeFromParentAndCleanup(true)a.findComps=nil MineProxy._tmpData.isQuickFindShow=false end end function
onRefreshMyMine(a,b)a.myMines[b.data]:setData(MineProxy._mainData.selfInfo[b.data])end function onTechChg(a)local b=math.
floor(MineProxy._tmpData.captureTime/3600)local c=false for d,e in ipairs(MineProxy._techData)do if e.open~=1 and b>=e.
hours_require then c=true end end a.techRP:setVisible(c)end function createMapComp(a)local b=a:getTouchPriority()a.mapTG=
TouchGroup:create()a.mapPanel=g.baseJsonUI:new("UI_mine_map")a.mapTG:addWidget(a.mapPanel)local c=ScrollViewAdapter:new()
local d=g.config.designSize.width local e=g.config.designSize.height local f=0 local h=g.config.designSize.width local i=
MAP_SIZE[1]if g.layerManager.is_need_selfAdaptation_bg then h=d*g.layerManager.selfAdaptation_scaleX f=(d-h)/2 a.mapPanel:
setScaleX(g.layerManager.selfAdaptation_scaleX)i=i*g.layerManager.selfAdaptation_scaleX end a.mapTG:setContentSize(CCSize(i,
MAP_SIZE[2]))local j=i/h c:regInfo(a.mapTG,h,e,b,1/j,1)a.scrollLayer=c:getScrollLayer()c:setPositionX(f)a:addChild(c,1)a.uiTG
=TouchGroup:create()a.uiTG:setTouchPriority(b-3)a:addChild(a.uiTG,3)a.uiPanel=g.baseJsonUI:new("UI_mine_main")a.uiTG:
addWidget(a.uiPanel)a.scrollLayer:setContentOffset(ccp((h-i)/2,(e-MAP_SIZE[2])/2))a.scrollLayer:setZoomScale(1/j)end function
enterShow(a,b)super.enterShow(a)a:initUI()end function clear(a)MineProxy.b_inMine=false BarrageProxy:leaveRoom()a:removeNote(
)if a.pageLVA then a.pageLVA:dispose()end a.broadcastView:dispose()for b,c in ipairs(a.pageMines)do c:dispose()c=nil end for
d,e in ipairs(a.myMines)do e:dispose()e=nil end a:removeRes()super.clear(a)end _B(_M,"setTouchPriorityForSelf",3736)function
refreshGuildComp(a,b)local c=MineProxy._tmpData c.bonusGuild=MineProxy:getPageGuildInfo(b)local d=#c.bonusGuild a.
bonusGuildLV:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]*d))if d~=0 then a.guildCompPnl:setVisible(true)a.
guildTipsImg:setVisible(false)a.bonusGuildLVA:resetData(c.bonusGuild)else a.guildCompPnl:setVisible(false)a.guildTipsImg:
setVisible(true)end a:setGuildCompState(1)end function setGuildCompState(a,b)local c=MineProxy._tmpData.bonusGuild local d=#c
if b==1 then a.guildCompImg:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]))a.bonusGuildLV:setPosition(ccp(0,-
GUILD_COMP_SIZE[2]*(d-1)))a.guildCompPnl:setPosition(ccp(0,-GUILD_COMP_SIZE[2]))a.guildCompClipPnl:setSize(CCSize(
GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]))a.guildCompBtn:setScaleY(1)else a.guildCompImg:setSize(CCSize(GUILD_COMP_SIZE[1],
GUILD_COMP_SIZE[2]*d))a.bonusGuildLV:setPosition(ccp(0,0))a.guildCompPnl:setPosition(ccp(0,-GUILD_COMP_SIZE[2]*d))a.
guildCompClipPnl:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]*d))a.guildCompBtn:setScaleY(-1)end a.guildCompState=b
end function refreshExecComp(a)local b=g.mainData.userdata a.execLab:setText(string.format("%d/%d",b.execution,b:excuLimit())
)end _B(_M,"onNewEnemyAppear",1397)function regNote(a)regNotification(g.noteConst.MINE_REFRESH_PAGE,a.onRefreshPage,a
)regNotification(g.noteConst.MINE_REFRESH_MY_MINE,a.onRefreshMyMine,a)regNotification(g.noteConst.MINE_REMOVE_FIND_COMP,a.
onRemoveFindComp,a)regNotification(g.noteConst.MINE_REFRESH_TECH_PANEL,a.onTechChg,a)g.mainData.userdata:bindSetter("level",a
.refreshExecComp,a)g.mainData.userdata:bindSetter("execution",a.refreshExecComp,a)g.mainData.mineData:bindSetter("bNewEnemy",
a.onNewEnemyAppear,a)end function removeNote(a)removeNotification(g.noteConst.MINE_REFRESH_PAGE,a)removeNotification(g.
noteConst.MINE_REFRESH_MY_MINE,a)removeNotification(g.noteConst.MINE_REMOVE_FIND_COMP,a)removeNotification(g.noteConst.
MINE_REFRESH_TECH_PANEL,a)g.mainData.userdata:unbindSetter("level",a)g.mainData.userdata:unbindSetter("execution",a)g.
mainData.mineData:unbindSetter("bNewEnemy",a)end _B(_M,"backScene",1203)function loadRes(a)local b=RES_CONST.ARM_PATH g.
assetManager:loadRes(string.format("%s%s",b,RES_CONST.HBS_MINE_ARM))g.assetManager:loadRes(string.format("%s%s",b,RES_CONST.
HJ_MINE_ARM))g.assetManager:loadRes(string.format("%s%s",b,RES_CONST.ZS_MINE_ARM))g.assetManager:loadRes(string.format("%s%s"
,b,RES_CONST.LANTERN_ARM))g.assetManager:loadRes(string.format("%s%s",b,RES_CONST.AURA_ARM))g.assetManager:addSpriteFrame(
"jsonUI/uiSourcePkg/mine")end function removeRes(a)local b=RES_CONST.ARM_PATH g.assetManager:removeRes(string.format("%s%s",b
,RES_CONST.HBS_MINE_ARM))g.assetManager:removeRes(string.format("%s%s",b,RES_CONST.HJ_MINE_ARM))g.assetManager:removeRes(
string.format("%s%s",b,RES_CONST.ZS_MINE_ARM))g.assetManager:removeRes(string.format("%s%s",b,RES_CONST.LANTERN_ARM))g.
assetManager:removeRes(string.format("%s%s",b,RES_CONST.AURA_ARM))g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/mine")
end function getGuideName(a)return"MineScene"end _B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)function guideProcess(
a,b)a._guideDto=b local c=nil if b.subFlag==2 then a:nextGuide()return end a:_guideLogic(cell:getGuideBtn())end _B(_M,
"_guideLogic",7382,"guideClear",108)end)_R("game/modules/mine/MineTechPanel",function(...)module(...,_SU"BasePanel",_PS)
MineProxy=_RM("mine.MineProxy"):ins()ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"MineTechItem=_RM
"mine.component.MineTechItem"function ctor(a,b,c)super.ctor(a,b)a.initData=c MineProxy:getTechInfo(function()a:initPanel()end
)end function initPanel(a)a.panel=g.baseJsonUI:new("UI_mine_techPanel")a:addWidget(a.panel)regNotification(g.noteConst.
MINE_REFRESH_TECH_PANEL,a.onTechChg,a)a:initComp()a:setBlackBg()end function initComp(a)a.captureTime=a.panel:getUIByName(
"Label_captureTime")a.effect=a.panel:getUIByName("Label_effect")a.backBtn=a.panel:getUIByName("Button_back")local b=a.panel:
getUIByName("ListView_tech")b:setDirection(SCROLLVIEW_DIR_VERTICAL)b:setTouchEnabled(true)b:setBounceEnabled(true)a.techLVA=
ListViewWithBaseCellAdapter:new()a.techLVA:regUI(b,MineTechItem,160,0,2,470,0)a.techLVA:resetData(MineProxy._techData)a:
onTechChg()a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createTabEvent",2599,"createTabSound"
,1920)function _refreshCaptureTime(a)if not a.captureTime then return end local hrs=math.floor((tonumber(MineProxy._tmpData.captureTime)or 0)/3600)a.captureTime:setText(string.format(lang("mine_1"),hrs))local lCap=a.panel and a.panel:getUIByName("Label_lCaptureTime")local bg=a.panel and a.panel:getUIByName("Image_5")if lCap then local lTxt=lCap:getStringValue()or""if lTxt~=""and string.sub(lTxt,-1)~=":"then lCap:setText(lTxt..":")end local wL=lCap:getContentSize().width local wV=a.captureTime:getContentSize().width local gap=8 local totalW=wL+gap+wV if bg then local curSz=bg:getSize()local newW=math.max(curSz.width,totalW+32)if newW>curSz.width then bg:setSize(CCSize(newW,curSz.height))end local startX=(newW-totalW)*0.5 lCap:setPositionX(startX+wL*lCap:getAnchorPoint().x)a.captureTime:setPositionX(startX+wL+gap+wV*a.captureTime:getAnchorPoint().x)else a.captureTime:setPositionX(lCap:getPositionX()+wL*(1-lCap:getAnchorPoint().x)+gap+wV*a.captureTime:getAnchorPoint().x)end end end function onTechChg(a)local b=0 for c,d in ipairs(MineProxy._techData)do if d.open==1 then b=b+d.bonus end end a.effect:
setText(string.format("%d%%",b/100))a:_refreshCaptureTime()end function getName(a)return g.panelNameConst.mineTechPanel end function clear(a
)removeNotification(g.noteConst.MINE_REFRESH_TECH_PANEL,a)if a.techLVA then a.techLVA:dispose()end super.clear(a)end end)_R(
"game/modules/mine/MineTechPopPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=require"ui.UIEffectUtil"
FrameRate=UIEffectUtil.FrameRate _B(_M,"clear",1642,"removeRes",1086,"loadRes",1083,"ctor",4662)function initLayout(a)a.
_panel=g.baseJsonUI:new"UI_mine_techPop"a._panel:addEvent(a:createEventTab())a:addWidget(a._panel)a:setBlackBg()a._name=a.
_panel:getUIByName"Label_name"a._value=a._panel:getUIByName"Label_value"a.backArmPnl=a._panel:getUIByName"Panel_backArm"a.
bgImg=a._panel:getUIByName"Image_bg"end _B(_M,"updateValue",3694,"playPanelEffect",7909,"playLabelEffect",6324,
"playSignalLabelAction",7650,"createEventTab",533)function getName(a)return g.panelNameConst.mineTechPopPanel end end)_R(
"game/modules/mine/component/MineEnemyItem",function(...)module(...,_SU"BaseListViewCell",_PS)MineProxy=_RM("mine.MineProxy")
:ins()function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_mine_enemyItem")a:addChild(a.panel)a.nameLab=a.panel:
getUIByName("Label_name")a.levelLab=a.panel:getUIByName("Label_level_num")a.FCLab=a.panel:getUIByName("Label_zhanli_num")a.
guildLab=a.panel:getUIByName("Label_guildName")a.attackNumLab=a.panel:getUIByName("Label_attackNum")a.mineImg=a.panel:
getUIByName("Image_mine")a.headPnl=a.panel:getUIByName("Panel_head")a.goBtn=a.panel:getUIByName("Button_go")end function
setData(a,b,c)super.setData(a,b,c)local d=MineProxy._propConfigData[b.templateId]if a.headImg then a.headImg:
removeFromParentAndCleanup(true)a.headImg=nil end a.headImg=g.userHeadManager:failedGet(b.utid,100,100,b.quality,b.dress_id)a
.headPnl:addNode(a.headImg)a.nameLab:setText(b.uname)a.levelLab:setText(b.level)a.FCLab:setText(b.fight_force)a.guildLab:
setText(b.guild)a.attackNumLab:setText(b.attack_num)a.mineImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.icon
))a.goBtn:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.
SOUND_CHAT_SEND_BTN)elseif c==TOUCH_EVENT_ENDED then local d=g.databaseManager.minePageReader:getRowById(a.data.page)local e,
f=d.field,d.page_order local h=a.data.position local i=function()g.moduleManager.close(g.panelNameConst.mineEnemyPanel)g.
moduleManager.open(g.panelNameConst.minePropPanel,MineProxy._pageData[e][f][h])end MineProxy:jumpToPage(e,f,i)end end)end _B(
_M,"dispose",3078)end)_R("game/modules/mine/component/MineGuildBonusItem",function(...)module(...,_SU"BaseListViewCell",_PS)
MineProxy=_RM("mine.MineProxy"):ins()function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_mine_guildCompItem")a:
addChild(a.panel)a.guildImg=a.panel:getUIByName("Image_guild")a.guildNameLab=a.panel:getUIByName("Label_guildName")a.
peopleNumImg=a.panel:getUIByName("Image_peopleNum")a.guildBonusImg=a.panel:getUIByName("Image_guildBonus")end function
setData(a,b,c)super.setData(a,b,c)a.guildNameLab:setText(b.guild)a.guildImg:loadTexture(g.databaseManager.clanIconReader:
getIconPathById(b.guild_icon))a.peopleNumImg:loadTexture(string.format("%smine/mine_people%d.png",g.resPathConst.UiSource,b.
num))a.guildBonusImg:loadTexture(string.format("%smine/mine_bonus%d.png",g.resPathConst.UiSource,MineProxy.guild_add[b.num]/
100))end end)_R("game/modules/mine/component/MineGuildSearchItem",function(...)module(...,_SU"BaseListViewCell",_PS)MineProxy
=_RM("mine.MineProxy"):ins()function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_mine_guildSearchItem")a:addChild(a.
panel)a.numberLab=a.panel:getUIByName("Label_number")a.pageLab=a.panel:getUIByName("Label_page")a.goButton=a.panel:
getUIByName("Button_go")end function setData(a,b)local c=g.databaseManager.minePageReader:getRowById(b.page)a.pageLab:
setText(string.format(lang("mine_27"),c.page_order))a.numberLab:setText(string.format(lang("mine_28"),b.num))a.goButton:
addTouchEventListener(function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
elseif b==TOUCH_EVENT_ENDED then local d=function()g.moduleManager.close(g.panelNameConst.mineGuildSearchPanel)end MineProxy:
jumpToPage(c.field,c.page_order,d)end end)end _B(_M,"dispose",224)end)_R("game/modules/mine/component/MineIconItem",function(
...)module(...,_SU"BaseListViewCell",_PS)MineProxy=_RM("mine.MineProxy"):ins()function ctor(a,b)super.ctor(a,b)a:setSize(
CCSizeMake(70,70))a:setTouchEnabled(true)a.panel=g.baseJsonUI:new("UI_mine_iconItem")a:addChild(a.panel)a.bgImg=a.panel:
getUIByName("Image_bg")a.pageLab=a.panel:getUIByName("Label_page")end _B(_M,"setData",5913)function setSelected(a)super.
setSelected(a)a.bgImg:loadTexture(string.format("%smine/mine_barItem2.png",g.resPathConst.UiSource))a.pageLab:setColor(ccc3(
0xff,0xff,0xff))MineProxy:jumpToPage(MineProxy._tmpData.pos[1],a.index,nil,true)end function cancelSelected(a)super.
cancelSelected(a)a.bgImg:loadTexture(string.format("%smine/mine_barItem1.png",g.resPathConst.UiSource))a.pageLab:setColor(
ccc3(0xec,0xd7,0xb7))end end)_R("game/modules/mine/component/MineMyMineItem",function(...)module(...,_SU"BaseUI",_PS)
MineProxy=_RM("mine.MineProxy"):ins()LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"MINESTATE_CAPTURE=MineProxy.
MINESTATE_CAPTURE MINESTATE_SETTLE=MineProxy.MINESTATE_SETTLE MINESTATE_NONE=MineProxy.MINESTATE_NONE function ctor(a,b)super
.ctor(a)a.panel=g.baseJsonUI:new("UI_mine_myMineItem")a:addChild(a.panel)a.settleLab=a.panel:getUIByName("Label_settle")a.
infoLab=a.panel:getUIByName("Label_info")a.bgImg=a.panel:getUIByName("Image_bg")g.util.addLabelStrokeHex(a.settleLab,"000000"
,1)g.util.addLabelStrokeHex(a.infoLab,"000000",1)end function setData(a,b)if a.timeLabA~=nil then a.timeLabA:dispose()a.
timeLabA=nil end if b.uid==g.mainData.userdata.uid then local c=MineProxy._propConfigData[b.templateId]local d,e=MineProxy:
handleLessTime(b.begin_time,c.default_time,c.final_protect_time,b.extend_num)if d==MINESTATE_NONE then a:setNoneProp()else a.
panel:setTouchEnabled(true)a.bgImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.timeLabA=
LessTimeLabelAdapter:new()a.timeLabA:regInfo(a.infoLab,nil,nil,function()a:setData(b)end,nil)a.timeLabA:setLessTime(e)if d==
MINESTATE_CAPTURE then a.settleLab:setText("")elseif d==MINESTATE_SETTLE then a.settleLab:setText(lang("mine_29"))end end
else a:setNoneProp()end a.panel:addTouchEventListener(function(a,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.
soundConst.SOUND_CHAT_SEND_BTN)elseif c==TOUCH_EVENT_ENDED then MineProxy:jumpToAndOpenMine(b)end end)end function
setNoneProp(a)a.bgImg:loadTexture(string.format("%smine/mine1.png",g.resPathConst.Icon))a.infoLab:setText(lang("mine_30"))a.
settleLab:setText("")a.panel:setTouchEnabled(false)end _B(_M,"createInstance",199,"dispose",3203)end)_R(
"game/modules/mine/component/MinePageMineItem",function(...)module(...,_SU"BaseUI",_PS)MineProxy=_RM("mine.MineProxy"):ins()
LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"RichTextConst=g.richTextConst UIEffectUtil=require"ui.UIEffectUtil"
RES_CONST=MineProxy.RES_CONST HEAD_POS={30,150}NOTE_USERHEAD="mine.userHead_%s"MINE_TX_DIC={}MINE_TX_DIC[5]=RES_CONST.
HJ_MINE_ARM MINE_TX_DIC[6]=RES_CONST.HBS_MINE_ARM MINE_TX_DIC[9]=RES_CONST.HJ_MINE_ARM MINE_TX_DIC[10]=RES_CONST.HBS_MINE_ARM
MINE_TX_DIC[11]=RES_CONST.ZS_MINE_ARM function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new"UI_mine_pageMineItem"a:addChild(a
.panel)a.emptyLab=a.panel:getUIByName"Label_isEmpty"a.headPnl=a.panel:getUIByName"Panel_head"a.nameLab=a.panel:getUIByName
"Label_name"a.levelLab=a.panel:getUIByName"Label_level"a.guildLab=a.panel:getUIByName"Label_guild"a.FCLab=a.panel:getUIByName
"Label_FC"a.userInfoPnl=a.panel:getUIByName"Panel_userInfo"a.guildBonusImg=a.panel:getUIByName"Image_guildBonus"a.backPnl=a.
panel:getUIByName"Panel_back"a.bgImg=a.panel:getUIByName"Image_bg"a.lanternImg=a.panel:getUIByName"Image_lantern"a.
mineNameImg=a.panel:getUIByName"Image_mine_name"g.util.addLabelStrokeHex(a.nameLab,"000000",1)g.util.addLabelStrokeHex(a.
levelLab,"000000",1)g.util.addLabelStrokeHex(a.FCLab,"000000",1)g.util.addLabelStrokeHex(a.emptyLab,"000000",1)g.util.
addLabelStrokeHex(a.guildLab,"000000",1)a.guildLab:setColor(ccc3(0xff,0xff,0xff))a.guildBonusImg:setVisible(false)a:addTX()
end function setData(a,b)if a.timer~=nil then g.timerManager:removeTimer(a.timer)a.timer=nil end a:removeHeadNote()local c=
MineProxy._propConfigData[b.templateId]a:refreshMineTX(b.templateId)a.bgImg:loadTexture(string.format("%smine/%s.png",g.
resPathConst.UiSource,c.scene_image))a.mineNameImg:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,c.
mine_word_name))if b.uid~=0 then local d,e=MineProxy:handleLessTime(b.begin_time,c.default_time,c.final_protect_time,b.
extend_num)if d==MINESTATE_NONE then a:setNoneProp()else local f={}local h=ImageView:create()h:loadTexture(string.format(
"%sicon/public_icon_LV.png",g.resPathConst.PublicSource))h:setAnchorPoint(ccp(0,0))h:setPosition(ccp(0,0))h:setSize(CCSize(27
,18))h:ignoreContentAdaptWithSize(false)local i={type=RichTextConst.TYPE_CUSTOM,node=h}table.insert(f,i)local j=g.
baseNumberImage:new(g.numberImageConst.LV_TYPE,-1)j:setText(b.level)i={type=RichTextConst.TYPE_CUSTOM,node=j}table.insert(f,i
)local k=Label:create()k:setText(string.format("%s",b.uname))k:setFontSize(20)k:setFontName"FZY4JW--GB1-0.ttf"g.util.
addLabelStrokeHex(k,"000000",1)k:setAnchorPoint(ccp(0,0))k:setPosition(ccp(2,-3))local l=k:getSize()local m=Layout:create()m:
setSize(CCSize(l.width,20))m:addChild(k)local n={type=RichTextConst.TYPE_CUSTOM,node=m}table.insert(f,n)if b.uid==g.mainData.
userdata.uid then a.auraArm:setVisible(true)else a.auraArm:setVisible(false)end a.lanternArm:setVisible(true)a.userInfoPnl:
setVisible(true)a.emptyLab:setVisible(false)a.nameLab:setText(b.uname)a.levelLab:setText(string.format("LV.%d",b.level))a.
FCLab:setText(string.format(lang"mine_31",g.util.dealNumToWanStr(b.fight_force)))local o if b.guild_id~=0 then a.guildLab:
setText(string.format(lang"mine_32",b.guild))o=MineProxy:getGuildBonusData(b.guild_id)else a.guildLab:setText""end if o~=nil
then a.guildBonusImg:setVisible(true)else a.guildBonusImg:setVisible(false)end a.headNote=string.format(NOTE_USERHEAD,tostring(b.pid)
)regNotification(a.headNote,a.onGetTrueHead,a)local p=g.userHeadManager:failedGet(b.utid,60,60,b.quality,b.dress_id)a:
addUserHead(p)local q=g.timeManager:getServerTime()local r=b.begin_time+c.default_time*(b.extend_num+1)+c.final_protect_time
local s=function()a:setData(b)end if r-q>0 then a.timer=g.timerManager:addTimer(r-q,nil,s,1,nil,nil)end end else a:
setNoneProp()end a.panel:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.
soundConst.SOUND_CHAT_SEND_BTN)a.bgImg:setScale(.9)g.util:shader(a.panel,1,true,true)elseif d==TOUCH_EVENT_ENDED then a.bgImg
:setScale(1)g.util:shader(a.panel,0,true,true)g.moduleManager.open(g.panelNameConst.minePropPanel,b)elseif d==
TOUCH_EVENT_CANCELED then a.bgImg:setScale(1)g.util:shader(a.panel,0,true,true)end end)end function setNoneProp(a)a:
removeUserHead()a.userInfoPnl:setVisible(false)a.lanternArm:setVisible(false)a.auraArm:setVisible(false)a.emptyLab:setText(
lang"mine_33")a.emptyLab:setVisible(true)end _B(_M,"onGetTrueHead",941,"addUserHead",6023,"removeUserHead",4987,
"removeHeadNote",2575,"createInstance",239,"dispose",4075)function addTX(a)g.assetManager:loadRes(string.format("%s%s",
RES_CONST.ARM_PATH,RES_CONST.LANTERN_ARM))a.lanternArm=CCArmature:create(RES_CONST.LANTERN_ARM)local b=a.lanternArm:
getAnimation()b:play(RES_CONST.LANTERN_ARM)a.lanternImg:addNode(a.lanternArm)g.assetManager:loadRes(string.format("%s%s",
RES_CONST.ARM_PATH,RES_CONST.AURA_ARM))a.auraArm=CCArmature:create(RES_CONST.AURA_ARM)local c=a.auraArm:getAnimation()c:play(
RES_CONST.AURA_ARM)a.backPnl:addNode(a.auraArm)end function refreshMineTX(a,b)if a.mineArm then a.mineArm:
removeFromParentAndCleanup(true)a.mineArm=nil end local c=MINE_TX_DIC[b]if c then g.assetManager:loadRes(string.format("%s%s"
,RES_CONST.ARM_PATH,c))a.mineArm=CCArmature:create(c)local d=a.mineArm:getAnimation()d:play(c)a.bgImg:addNode(a.mineArm)end
end end)_R("game/modules/mine/component/MineReportItem",function(...)module(...,_SU"BaseListViewCell",_PS)MineProxy=_RM(
"mine.MineProxy"):ins()POS_CONST={x=20,y=90,w=715,h=54}FILED_NAME={lang("mine_34"),lang("mine_35")}function ctor(a,b)super.
ctor(a,b)a.panel=g.baseJsonUI:new("UI_mine_reportItem")a:addChild(a.panel)a.timeLab=a.panel:getUIByName("Label_time")a.bgImg=
a.panel:getUIByName("Image_bg")end function setData(a,b,c)super.setData(a,b,c)a.timeLab:setText(os.date("%y-%m-%d %X",tonumber(b.attack_time or b.time)or 0))local d=g.databaseManager.minePageReader:getRowById(b.page)if not d then return end local e=MineProxy._propConfigData[d.mine_ids[b.
position]]if not e then return end local hrA=g.databaseManager.heroReader:getRowById(b.attack_utid or 1)local f=hrA and hrA.init_quality or 4 local hrD=g.databaseManager.heroReader:getRowById(b.defend_utid or 2)local h=hrD and hrD.init_quality or 4 local i local j={}local k=string.format(lang("mine_36"),g.qualityColourConst.
getColorStrByQid(f),b.attack_uname or b.uname or"",g.qualityColourConst.getColorStrByQid(h),b.defend_uname or"",FILED_NAME[d.field]or"",d.page_order or 1)
local l=g.richTextUtil:hypertextToTable(k)local m=ImageView:create()m:loadTexture(string.format("%sword/%s.png",g.
resPathConst.PublicSource,e.mine_word_name))m:setAnchorPoint(ccp(0,0))local n=m:getSize()local o=Layout:create()o:addChild(m)
o:setSize(CCSize(24*3,24))m:setPosition(ccp(0,-(n.height-24)/2))i={type=g.richTextConst.TYPE_CUSTOM,node=o}table.insert(l,i)
local p={fontSize=24,color=ccc3(0xff,0xc8,0x5c)}a.reportText=g.richTextUtil:createRichTextFromTable(l,CCSizeMake(POS_CONST.w,
POS_CONST.h),p)a.reportText:setAnchorPoint(ccp(0,1))a.panel:addChild(a.reportText)a.reportText:setPosition(ccp(POS_CONST.x,
POS_CONST.y))end _B(_M,"clearData",3321,"dispose",3322)end)_R("game/modules/mine/component/MineTechItem",function(...)module(
...,_SU"BaseListViewCell",_PS)MineProxy=_RM("mine.MineProxy"):ins()function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new(
"UI_mine_techItem")a:addChild(a.panel)a.nameLab=a.panel:getUIByName("Label_name")a.conditionLab=a.panel:getUIByName(
"Label_condition")a.explainLab=a.panel:getUIByName("Label_explain")a.costLab=a.panel:getUIByName("Label_cost")a.stateImg=a.
panel:getUIByName("Image_state")a.openBtn=a.panel:getUIByName("Button_open")a.techImg=a.panel:getUIByName("Image_tech")a.
openPanel=a.panel:getUIByName("Panel_open")a.openBtn:enableTitleStroke(ccc3(0,0,0),1,true)end function setData(a,b,c)a.
nameLab:setText(b.name)a.costLab:setText(b.cost[1][2])a.techImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.
icon))local d=math.floor((tonumber(MineProxy._tmpData.captureTime)or 0)/3600)if b.open==1 then a.openPanel:setVisible(false)a.conditionLab:
setVisible(false)a.stateImg:setVisible(true)a.stateImg:loadTexture(string.format("%sicon/public_icon_yikaiqi.png",g.
resPathConst.PublicSource))elseif d>=b.hours_require then a.openPanel:setVisible(true)a.conditionLab:setVisible(true)a.
stateImg:setVisible(false)a.conditionLab:setText(lang("mine_40"))a.conditionLab:setColor(ccc3(0x52,0xf9,0x1e))a.openBtn:
setVisible(true)a.openBtn:setTouchEnabled(true)local e={Button_open=function()MineProxy:openTech(b.id,function()a:setData(b,c
)end)end}a.panel:addEvent(e)e={Button_open=g.soundConst.SOUND_UI_NORMAL_CLICK}a.panel:addTouchBeginSoundMap(e)else a.
openPanel:setVisible(false)a.conditionLab:setVisible(true)a.stateImg:setVisible(true)a.stateImg:loadTexture(string.format(
"%sicon/public_icon_weikaiqi.png",g.resPathConst.PublicSource))a.conditionLab:setText(string.format(lang("mine_41"),b.
hours_require))a.conditionLab:setColor(ccc3(0xca,0x95,0x43))a.openBtn:setVisible(false)a.openBtn:setTouchEnabled(false)end a.
explainLab:setText(string.format(lang("mine_42"),b.bonus/100))end end)
