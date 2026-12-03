local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/mineCs/EnMineCsProxy",function(...) module(...,seeall("lib.Class"),_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
_ins=nil
_B(_M,"ins",951)
function jumpToMineByServerIdAndPid(a,b,c,d)MineCsProxy:getMineByServerIdAndPid(b,c,d)end end)
_R("game/modules/mineCs/MineCsEnemyPanel",function(...) module(...,_SU"BasePanel",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
EditBox=_RU"EditBox"
MineEnemyItem=_RM"mineCs.component.MineCsEnemyItem"
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
MineCsProxy:getEnemyInfo(
function()
a:initPanel()
end
)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_mineCs_enemy")
a:addWidget(a.panel)
a:initComp()
a:setBlackBg()
end
function initComp(a)
a.searchBtn=a.panel:getUIByName("Button_search")
a.inputBgImg=a.panel:getUIByName("Image_inputBg")
a.searchBtn:enableTitleStroke(ccc3(0,0,0),1,true)
local b=a.panel:getUIByName("ListView_enemy")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.enemyLVA=ListViewWithBaseCellAdapter:new()
a.enemyLVA:regUI(b,MineEnemyItem,120,0,1,880,0)
a.enemyLVA:resetData(MineCsProxy._mainData.enemyData)
a:initInputBox()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initInputBox",6748)
function createTabEvent(a)
local b={}
b["Button_close"]=
function()
a:close()
end
b["Button_search"]=
function()
local b=a.inputBox:getText()
local c=MineCsProxy:searchEnemy(b)
if c~=false then
a.enemyLVA:resetData(c)
end
end
return b
end
_B(_M,"createTabSound",3346)
function getName(a)return g.panelNameConst.mineCsEnemyPanel end
_B(_M,"setTouchPriorityForSelf",3735)
function clear(a)
if a.enemyLVA then
a.enemyLVA:dispose()
end
MineCsProxy._mainData.enemyData=nil
super.clear(a)
end end)
_R("game/modules/mineCs/MineCsGuildSearchPanel",function(...) module(...,_SU"BasePanel",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MineGuildSearchItem=_RM"mineCs.component.MineCsGuildSearchItem"
TabButtonList=_RU"TabButtonList"
function ctor(a,b,c)
super.ctor(a,b)
a.initField=MineCsProxy._tmpData.pos[1]
MineCsProxy:getGuildMine(
a.initField,
function()
a:initPanel()
end
)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_mineCs_guildSearchPanel")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_guildMine")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.guildMineLVA=ListViewWithBaseCellAdapter:new()
a.guildMineLVA:regUI(b,MineGuildSearchItem,77,0,1,500,0)
a:tabsBtnHandler(a.initField)
end
function tabsBtnHandler(a,b)
MineCsProxy:getGuildMine(
b,
function()
a.guildMineLVA:resetData(MineCsProxy._tmpData.guildMine[b])
end
)
end
function getName(a)return g.panelNameConst.mineCsGuildSearchPanel end
function clear(a)
MineCsProxy._tmpData.guildMine={}
if a.guildMineLVA then
a.guildMineLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/mineCs/MineCsPropPanel",function(...) module(...,_SU"BasePanel",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
MINESTATE_CAPTURE=MineCsProxy.MINESTATE_CAPTURE
MINESTATE_SETTLE=MineCsProxy.MINESTATE_SETTLE
MINESTATE_NONE=MineCsProxy.MINESTATE_NONE
POSCONST={
{x=-116,y=-50},
{x=74,y=-50},
{x=264,y=-50},
}
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
MineCsProxy._tmpData.pos[3]=c.position
a:initPanel()
a:setOutSideClose(true)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_mineCs_detailPanel")
regNotification(
g.noteConst.MINECS_REFRESH_PROP_PANEL,
function(a)
a:refreshData(a.initData)
end,
a
)
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo()
local b=a.initData
local c=MineCsProxy._propConfigData[b.templateId]
a.captureBtn=a.panel:getUIByName("Button_capture")
a.extendBtn=a.panel:getUIByName("Button_extend")
a.endCaptureBtn=a.panel:getUIByName("Button_endCapture")
a.headPnl=a.panel:getUIByName("Panel_head")
a.mineName=a.panel:getUIByName("Label_title")
a.outputLab1=a.panel:getUIByName("Label_output1")
a.guildBonusLab=a.panel:getUIByName("Label_guildBonus")
a.expectTimeLab=a.panel:getUIByName("Label_expectTime")
a.expectOutputLab1=a.panel:getUIByName("Label_expectOutput1")
a.captureTimeLab=a.panel:getUIByName("Label_captureTime")
a.settleLab=a.panel:getUIByName("Label_isSettle")
a.ownerLab=a.panel:getUIByName("Label_owner")
a.captureCostLab=a.panel:getUIByName("Label_captureCost")
a.extendCostLab=a.panel:getUIByName("Label_extendCost")
a.timeProgress=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_captureTime"))
a.FCPnl=a.panel:getUIByName("Panel_FC")
a.ZDLLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.ZDLLab:setPosition(ccp(62,10))
a.FCPnl:addChild(a.ZDLLab)
a.bgImg=a.panel:getUIByName("Image_bg")
a.captureInfoPnl=a.panel:getUIByName("Panel_captureInfo")
a.extendInfoPnl=a.panel:getUIByName("Panel_extendInfo")
g.util.addLabelStrokeHex(a.extendCostLab,"000000",1)
g.util.addLabelStrokeHex(a.captureCostLab,"000000",1)
g.util.addLabelStrokeHex(a.mineName,"2d1a08",1)
a.extendBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.endCaptureBtn:enableTitleStroke(ccc3(0,0,0),1,true)
local d,e
for f=1,3 do
d=g.priceIconFactory:createIconByTable(c.box[f],g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_UI_DIANJIBAOXIANG)
d:setAnchorPoint(ccp(0.5,0.5))
d:setBgVisible(false)
a.bgImg:addChild(d)
d:setPosition(ccp(POSCONST[f].x,POSCONST[f].y))
e=Label:create()
e:setFontSize(18)
e:setText(string.format(lang("mineCs_1"),c.default_time*f/3600))
e:setAnchorPoint(ccp(0.5,0.5))
e:setPosition(ccp(36,0))
g.util.addLabelStrokeHex(e,"000000",1)
d:addChild(e)
end
a:refreshData(b)
a.panel:addEvent(a:createTabEvent(b))
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a,b)
local c={}
c["Button_extend"]=
function()
MineCsProxy:extend(b)
end
c["Button_endCapture"]=
function()
local c=
function()
MineCsProxy:endCapture(b)
g.moduleManager.close(a:getName())
end
local d=string.format(lang("mineCs_2"))
g.alertManager:showAlert(d,c,lang("mineCs_3"),nil)
end
c["Button_capture"]=
function()
MineCsProxy:attack(b)
end
return c
end
_B(_M,"createTabSound",4378)
function refreshData(a,b)
local c=MineCsProxy._propConfigData[b.templateId]
if a.captureTimerA~=nil then
a.captureTimerA:dispose()
a.captureTimerA=nil
end
a.mineName:setText(c.name)
a.outputLab1:setText(c.base_reward[1][3])
if b.pid~=0 then
local d,e=MineCsProxy:handleLessTime(b.begin_time,c.default_time,c.final_protect_time,b.extend_num)
if d==MINESTATE_NONE then
a:setNoneProp(c)
else
local f
local h
if b.guild_id~=0 then
f=MineCsProxy:getGuildBonusData(b.guild_id,b.group_id)
end
if f then
a.guildBonusLab:setText(string.format(lang("mineCs_4"),MineCsProxy.guild_add[f.num]/100))
else
a.guildBonusLab:setText("")
end
a.guildBonusLab:setText("")
if g.util:isMeBySidAndPid(b.pid,b.server_id)then
a.captureBtn:setVisible(false)
a.captureBtn:setTouchEnabled(false)
a.extendBtn:setVisible(true)
a.extendBtn:setTouchEnabled(true)
a.endCaptureBtn:setVisible(true)
a.endCaptureBtn:setTouchEnabled(true)
if b.extend_num>=c.longer_limit then
a.extendInfoPnl:setVisible(false)
a.extendBtn:loadTextureNormal(string.format("%s%s%d.png",g.resPathConst.PublicSource,"button/public_button_yanchang",1))
g.util:shader(a.extendBtn,1,true)
else
local i=g.util.getCostByTimes(c.longer_cost,b.extend_num)
a.extendInfoPnl:setVisible(true)
a.extendCostLab:setText(i)
a.extendBtn:loadTextureNormal(string.format("%s%s%d.png",g.resPathConst.PublicSource,"button/public_button_yanchang",b.extend_num))
end
else
a.captureBtn:setVisible(true)
a.captureBtn:setTouchEnabled(true)
if next(c.capture_cost)==nil then
a.captureInfoPnl:setVisible(false)
a.captureBtn:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_zhanling"))
else
a.captureInfoPnl:setVisible(true)
a.captureCostLab:setText(c.capture_cost[1][2])
a.captureBtn:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_zhanlingyuanbao"))
end
a.extendBtn:setVisible(false)
a.extendBtn:setTouchEnabled(false)
a.endCaptureBtn:setVisible(false)
a.endCaptureBtn:setTouchEnabled(false)
end
local j=g.userHeadManager:failedGet(b.utid,60,60,b.quality,b.dress_id)
a:addUserHead(j)
a.ownerLab:setText(string.format("%s.s%d",b.uname,b.server_id%10000))
a.FCPnl:setVisible(true)
a.ZDLLab:setText(b.fight_force)
local k=c.default_time*(1+b.extend_num)/3600
a.expectTimeLab:setText(string.format(lang("mineCs_1"),k))
local l=MineCsProxy:calcuRewardPerHour(c.base_reward[1][3],b.level)
a.expectOutputLab1:setText(math.floor(k*l*(1+b.bonus/10000)))
local m=function(b,c)
local d=b-c
a:captureTimerNormalHandler(d,b)
return g.timeUtil:getTimeString(d)
end
a.captureTimerA=LessTimeLabelAdapter:new()
a.captureTimerA:regInfo(a.captureTimeLab,m,c.default_time*(b.extend_num+1),function()a:refreshData(a.initData)end,nil)
if e<0 then
e=0
end
a.captureTimerA:setLessTime(e)
if d==MINESTATE_CAPTURE then
a.settleLab:setText("")
elseif d==MINESTATE_SETTLE then
a.settleLab:setText(lang("mineCs_5"))
end
end
else
a:setNoneProp(c)
end
end
function setNoneProp(a,b)
local c=g.mainData.userdata
a.guildBonusLab:setText("")
a.ownerLab:setText(lang("mineCs_6"))
a.FCPnl:setVisible(false)
local d=b.default_time/3600
a.expectTimeLab:setText(string.format(lang("mineCs_1"),d))
local e=MineCsProxy:calcuRewardPerHour(b.base_reward[1][3],c.level)
a.expectOutputLab1:setText(math.floor(d*e))
a.captureTimeLab:setText("00:00:00")
a.settleLab:setText("")
a.captureBtn:setVisible(true)
a.captureBtn:setTouchEnabled(true)
if next(b.capture_cost)==nil then
a.captureInfoPnl:setVisible(false)
a.captureBtn:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_zhanling"))
else
a.captureInfoPnl:setVisible(true)
a.captureCostLab:setText(b.capture_cost[1][2])
a.captureBtn:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_zhanlingyuanbao"))
end
a.extendBtn:setVisible(false)
a.extendBtn:setTouchEnabled(false)
a.endCaptureBtn:setVisible(false)
a.endCaptureBtn:setTouchEnabled(false)
end
function captureTimerNormalHandler(a,b,c)
local d=a.initData
local e=MineCsProxy._propConfigData[d.templateId]
a.timeProgress:setPercent(b/(e.default_time*3)*100)
end
_B(_M,"addUserHead",4299,"removeUserHead",2258)
function reOpen(a,b)a._resourcesUI:backShow()end
function clear(a)
removeNotification(g.noteConst.MINECS_REFRESH_PROP_PANEL,a)
a._resourcesUI:dispose()
MineCsProxy._tmpData.pos[3]=nil
if a.captureTimerA~=nil then
a.captureTimerA:dispose()
a.captureTimerA=nil
end
super.clear(a)
end
function getName(a)return g.panelNameConst.mineCsPropPanel end end)
_R("game/modules/mineCs/MineCsProxy",function(...) module(...,_SC"BaseProxy",_PS)FightProxy=require"game.battle.fight.FightProxy":ins()TemplateItem=_RS"item.TemplateItem"CopyAccountDto=_RS"copy.CopyAccountDto"BarrageProxy=_RM("barrage.BarrageProxy"):ins()MineCsData=g.mainData.mineCsData RES_CONST={ARM_PATH="common/",SCENE_UP_ARM="juntuanzhanTX_cj_sha",AURA_UP_ARM="juntuanzhanTX_chengchi_up",AURA_DOWN_ARM="juntuanzhanTX_chengchi_down"}FIELDNUMCONST=1 CAPTURENUMCONST=1 MAX_REPORT=50 MINESTATE_CAPTURE=1 MINESTATE_SETTLE=2 MINESTATE_NONE=3 _ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.userdata,g.mainData.mineCsData}end
function ctor(a,...)super.ctor(a)a.reportFull=true a.b_inMine=false a._notReady=3 a._tmpData={}a._tmpData.guildMine={}a._tmpData.isQuickFindShow=false a._pageData={}a._mainData={}a._techData={}a.guild_add={}for b,c in ipairs(g.databaseManager.mineCsConfigReader:getRowById(1).guild_add)do a.guild_add[c[1]]=c[2]end a._propConfigData={}a._pageConfigData={}a._timerManager={page={},my={}}for d=1,FIELDNUMCONST do a._pageConfigData[d]={}a._pageData[d]={}a._pageConfigData[d].possibleMine={}end for e,f in ipairs(g.databaseManager.mineCsPropReader:getAllIds())do a._propConfigData[f]=g.databaseManager.mineCsPropReader:getRowById(f)local h=a._propConfigData[f].be_area for i,j in ipairs(h)do table.insert(a._pageConfigData[j].possibleMine,f)end end for k,l in pairs(g.databaseManager.mineCsTechReader:getAllIds())do local m=g.databaseManager.mineCsTechReader:getRowById(l)a._techData[l]=clone(m,true)end end
function _myGetData(a,b,c,d)if a._notReady==0 then b()else if d==0 then local e=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d" and page_order = "%d"',c,1))g.network:sendMsg(g.netConst.CS_MINECS_GET_MY_PAGE_INFO,function(c)a:onGetPageInfo(c)for d,e in pairs(c)do local f=g.databaseManager.mineCsPageReader:getRowById(d)a._tmpData.pos={f.field,f.page_order,nil}end a:_myCheckDataAvailable(b)end,{c,e[1]})else local f=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d" and page_order = "%d"',c,d))g.network:sendMsg(g.netConst.CS_MINECS_GET_PAGE_INFO,function(e)a:onGetPageInfo(e)a._tmpData.pos={c,d,nil}a:_myCheckDataAvailable(b)end,{f[1]})end g.network:sendMsg(g.netConst.CS_MINECS_GET_SELF_INFO,function(c)for d,e in pairs(c)do a._mainData[d]=e end local f={}local h=g.mainData.userdata for i,j in ipairs(a._mainData.selfInfo)do a:processMineData(j)j.templateId=g.databaseManager.mineCsPageReader:getRowById(j.page).mine_ids[j.position]local k=a._propConfigData[j.templateId]j.pid=h.pid j.server_id=h.server_id f[k.capture_type]=j end for l=1,CAPTURENUMCONST do if f[l]==nil then f[l]={pid=0,server_id=0,page=0,position=0,begin_time=0,extend_num=0}end end a._mainData.selfInfo=f a:_myCheckDataAvailable(b)end,{})g.network:sendMsg(g.netConst.CS_MINECS_GET_TECHINFO,function(c)a:onGetTechInfo(c,function()a:_myCheckDataAvailable(b)end)end,{})end end
_B(_M,"_myCheckDataAvailable",3389)
function addData(a)g.network:regPushCallback(g.netConst.SC_MINECS_REFRESH_MINE,function(b)a:onRefreshMine(b)end)end
function getTechInfo(a,b)g.network:sendMsg(g.netConst.CS_MINECS_GET_TECHINFO,function(c)a:onGetTechInfo(c,b)end,{})end
function openTech(a,b,c)local d=g.databaseManager.mineCsTechReader:getRowById(b)local e=d.cost if not g.spendManager:checkIsEnoughByFixTb(e,true)then else g.network:sendMsg(g.netConst.CS_MINECS_OPEN_TECH,function(d)a:onOpenTech(d,b,e,c)end,{b})end end
function getEnemyInfo(a,b)g.network:sendMsg(g.netConst.CS_MINECS_GET_ENEMY_INFO,function(c)a:onGetEnemyInfo(c,b)end,{})end
function quickFind(a,b)g.network:sendMsg(g.netConst.CS_MINECS_QUICK_SEARCH,function(b)a:onQuickFind(b)end,{a._tmpData.pos[1],b})end
function leaveMine(a)g.network:sendMsg(g.netConst.CS_MINECS_LEAVE_MINE,function(b)a:onLeaveMine(b)end,{})end
function attack(a,b)local c=g.databaseManager.mineCsPropReader:getRowById(b.templateId)local d=false if b.pid~=0 then local e,f=a:handleLessTime(b.begin_time,c.default_time,c.final_protect_time,b.extend_num)if e==MINESTATE_NONE then d=true end else d=true end if not g.spendManager:checkIsEnoughByFixTb(c.win_execution_cost,true)then elseif not g.spendManager:checkIsEnoughByFixTb(c.capture_cost,true)then else local h=a._mainData.selfInfo[c.capture_type]local i,j,k if h.templateId then i=g.databaseManager.mineCsPropReader:getRowById(h.templateId)j,k=a:handleLessTime(h.begin_time,i.default_time,i.final_protect_time,h.extend_num)else j=MINESTATE_NONE end if g.util:isMeBySidAndPid(h.pid,h.server_id)and j~=MINESTATE_NONE then if c.capture_type==1 then g.alertSuspend:showAlert(lang"mineCs_7")else g.alertSuspend:showAlert(lang"mineCs_8")end elseif d~=true and c.pvp_protect==1 then g.alertSuspend:showAlert(lang"mineCs_9")else local l=clone(b)g.network:sendMsg(g.netConst.CS_MINECS_ATTACK,function(b)a:onAttack(b,l,d)end,{b.page,b.position,b.server_id,b.pid})end end end
function endCapture(a,b)g.network:sendMsg(g.netConst.CS_MINECS_END_CAPTURE,function(b)a:onEndCapture(b)end,{b.page,b.position})end
function extend(a,b)local c=g.databaseManager.mineCsPropReader:getRowById(b.templateId)local d={}local e=g.util.getCostByTimes(c.longer_cost,b.extend_num)table.insert(d,{2,e})table.insert(d,c.win_execution_cost[1])if b.extend_num==c.longer_limit then g.alertSuspend:showAlert(lang"mineCs_10")elseif not g.spendManager:checkIsEnoughByFixTb(d,true)then else g.network:sendMsg(g.netConst.CS_MINECS_EXTEND,function(b)a:onExtend(b,d,c.default_time)end,{b.page,b.position})end end
function getGuildMine(a,b,c)if a._tmpData.guildMine[b]then c()else g.network:sendMsg(g.netConst.CS_MINECS_GET_GUILDMINE,function(d)a:onGetGuildMine(d,b,c)end,{b})end end
function getMineByServerIdAndPid(a,b,c,d)g.network:sendMsg(g.netConst.CS_MINECS_GET_MINE_BY_SERVERID_AND_PID,function(b)a:onGetMineByServerIdAndPid(b,d)end,{b,c})end
function onGetTechInfo(a,b,c)if type(b)~="table"then return end for d,e in pairs(b)do a._mainData[d]=e end for f,h in ipairs(a._techData)do h.open=nil end for i,j in ipairs(a._mainData.opened_tech)do a._techData[j].open=1 end a._mainData.opened_tech=nil a._tmpData.captureTime=a:getTotleCaptureTime()sendNotification(g.noteConst.MINECS_REFRESH_TECH_PANEL)if c then c()end end
function onOpenTech(a,b,c,d,e)g.spendManager:spendByFixTb(d)a._techData[c].open=1 sendNotification(g.noteConst.MINECS_REFRESH_TECH_PANEL)e()local f={}f.name=lang"mineCs_11"f.value=string.format("+%d%%",a._techData[c].bonus/100)g.moduleManager.open(g.panelNameConst.mineCsTechPopPanel,f)end
function onGetEnemyInfo(a,b,c)if type(b)~="table"then return end for d,e in pairs(b)do a:processMineData(e)e.templateId=g.databaseManager.mineCsPageReader:getRowById(e.page).mine_ids[e.position]end local f=function(a,b)if a.attack_num>b.attack_num then return true elseif a.attack_num==b.attack_num then return a.update_time>b.update_time else return false end end table.sort(b,f)a._mainData.enemyData=b if c then c()end end
function onQuickFind(a,b)if b.ret=="ok"then local c for d,e in pairs(b.pageInfo)do c=d end local f=g.databaseManager.mineCsPageReader:getRowById(c)local h=f.field local i=f.page_order a:onJumpToPage(b.pageInfo,h,i)else g.alertSuspend:showAlert(lang"mineCs_12")end end
function onLeaveMine(a,b)local c=a._mainData.selfInfo[1]if c and g.util:isMeBySidAndPid(c.pid,c.server_id)then local d=a._propConfigData[c.templateId]MineCsData.noticeTime=MineCsData:calMineFinishTime(c.begin_time,c.extend_num,d.default_time,d.final_protect_time)else MineCsData.noticeTime=0 end g.network:removePushCallback(g.netConst.SC_MINECS_REFRESH_MINE)a:checkRedPointAndNotice()a._notReady=3 a._tmpData={}a._tmpData.guildMine={}a._tmpData.isQuickFindShow=false a._pageData={}a._mainData={}a._timerManager={page={},my={}}for e=1,FIELDNUMCONST do a._pageData[e]={}end AudioEngine.stopEffectByID(g.soundConst.SOUND_MINE_BACKGROUND)g.moduleManager.backScene()end
function onAttack(a,b,c,d)if b.ret=="ok"then c.fight_force=b.fight_force local e=g.mainData.userdata local f={}f.isEmpty=d if d then a._tmpData.oppoInfo={name=lang"mineCs_13"}else a._tmpData.oppoInfo={pid=c.pid,name=string.format("%s.s%d",c.uname,c.server_id%10000)}f.myInfo={name=string.format("%s.s%d",e.uname,e.server_id%10000),quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=e.utid}f.oppoInfo={name=string.format("%s.s%d",c.uname,c.server_id%10000),quality=c.quality,fc=b.fight_force,htid=c.utid}if not c.quality then end end a._tmpData.oppoInfo.fc=b.fight_force BarrageProxy:showBarrageLayer(false)FightProxy:decodeFightReport(b.battleRecord)local h=g.databaseManager.mineCsPropReader:getRowById(c.templateId)local i=g.databaseManager.currentConfigReader:getRowById(1).mine_jump local j={}j.isJump=true FightProxy:setFightBaseData(j)a._tmpData.battleCB=function(d)a:battleCB(d,c,b)end g.moduleManager.close(g.panelNameConst.mineCsPropPanel)g.battleManager:creatFight(g.fightConst.MINECS,f)else if b.ret=="pvp_protect"then g.alertSuspend:showAlert(lang"mineCs_15")elseif b.ret=="fighting"then g.alertSuspend:showAlert(lang"mineCs_16")elseif b.ret=="defenderChg"then g.alertSuspend:showAlert(lang"mineCs_17")elseif b.ret=="lock"then g.alertSuspend:showAlert(lang"mineCs_18")elseif b.ret=="protected"then g.alertSuspend:showAlert(lang"mineCs_19")end end end
function battleCB(a,b,c,d)local e=b.result local f=CopyAccountDto:new()local h=g.mainData.userdata local i=string.format("%s.s%d",h.uname,h.server_id%10000)local j=g.mainData.heroFormationData:getFc()f.myInfo={name=i,fc=j}f.friendInfo=a._tmpData.oppoInfo f.fightReportId=b.data.brid f.fightReport=d.battleRecord f.isInterService=true f.formationMsgMethod=g.netConst.CS_MINECS_GET_FORMATION_DATA f.formationMsgData={c.server_id,c.pid,c.uid}if f.friendInfo.pid then f.isRobot=false else f.isRobot=true end local k={}local l=g.databaseManager.mineCsPropReader:getRowById(c.templateId)local m if e==1 then m=l.win_execution_cost[1]else m=l.lose_execution_cost[1]end table.insert(k,m)if e==1 then m=l.capture_cost[1]else m=l.lost_gold_cost[1]end table.insert(k,m)g.spendManager:spendByFixTb(k)local n=l.exp_reward[1]+l.exp_reward[2]*g.mainData.userdata.level g.mainData.heroFormationData:addExp2MajorHero(n)f.type=CopyAccountDto.TYPE_MINE_CS f.resource={{999,0,n}}f.htid=g.mainData.userdata.utid if e==1 then f.backCb=function()AudioEngine.playEffectByID(g.soundConst.SOUND_ENVELOPE_OPEN_FLASH)g.moduleManager.backScene()end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=f})elseif e==0 then f.backCb=function()g.moduleManager.backScene()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})end end
function onSendResult(a,b,c)if b.ret=="ok"then elseif b.ret=="lock"then g.alertSuspend:showAlert(lang"mineCs_18")elseif b.ret=="timeout"then g.alertSuspend:showAlert(lang"mineCs_20")end end
function onEndCapture(a,b)if b.ret=="ok"then g.alertSuspend:showAlert(lang"mineCs_21",nil,1)elseif b.ret=="lock"then g.alertSuspend:showAlert(lang"mineCs_18")else g.alertSuspend:showAlert(lang"mineCs_22")end end
function onExtend(a,b,c,d)if b.ret=="ok"then g.alertSuspend:showAlert(string.format(lang"mineCs_23",d/3600),nil,1)g.spendManager:spendByFixTb(c)elseif b.ret=="lock"then g.alertSuspend:showAlert(lang"mineCs_18")else g.alertSuspend:showAlert(lang"mineCs_22")end end
_B(_M,"onGetGuildMine",7178)
function onGetMineByServerIdAndPid(a,b,c)local d=b[1]local e if not d then e=false g.alertSuspend:showAlert(lang"mineCs_24")else e=true local f=g.databaseManager.mineCsPageReader:getRowById(d.page)if a.b_inMine then a:jumpToPage(f.field,f.page_order)else g.moduleManager.open(g.sceneNameConst.mineCsScene,{field=f.field,page=f.page_order},true)end end if c then c(e)end end
function onRefreshMine(a,b)a:processMineData(b)local c=b c.page=tonumber(c.page)local d=g.databaseManager.mineCsPageReader:getRowById(b.page)local e=d.field local f=d.page_order local h=a._pageData[e][f]if h~=nil then for i,j in pairs(b)do h[b.position][i]=j end if a._tmpData.pos[1]==e and a._tmpData.pos[2]==f then a._tmpData.isTouchJump=true sendNotification(g.noteConst.MINECS_REFRESH_PAGE,{notChgField=false,data=h})a._tmpData.isTouchJump=false if b.position==a._tmpData.pos[3]then sendNotification(g.noteConst.MINECS_REFRESH_PROP_PANEL)end end end local k=g.databaseManager.mineCsPageReader:getRowById(c.page).mine_ids[c.position]local l=g.databaseManager.mineCsPropReader:getRowById(k)if g.util:isMeBySidAndPid(c.pid,c.server_id)then local m=a._mainData.selfInfo[l.capture_type]for n,o in pairs(c)do m[n]=o end m.templateId=k sendNotification(g.noteConst.MINECS_REFRESH_MY_MINE,l.capture_type)else for p,q in ipairs(a._mainData.selfInfo)do if q.page==c.page and q.position==c.position then for r,s in pairs(c)do q[r]=s end q.templateId=k sendNotification(g.noteConst.MINECS_REFRESH_MY_MINE,p)break end end end end
function sendGetAllReport(a,b)g.network:sendMsg(g.netConst.CS_MINECS_GET_ALL_REPORT,function(c)a:onGetAllReport(c,b)end,{})end
_B(_M,"onGetAllReport",3769)
function refreshReport(a)if a.isRefreshLock or a.reportFull then return end a.isRefreshLock=true local b=a._reportData[#a._reportData].id g.network:sendMsg(g.netConst.CS_MINECS_GET_ALL_REPORT,function(b)a:onRefreshReport(b)end,{b})end
function onRefreshReport(a,b)if#b<MAX_REPORT then a.reportFull=true end for c,d in ipairs(b)do table.insert(a._reportData,d)end sendNotification(g.noteConst.MINECS_REFRESH_REPORT_PANEL)a.isRefreshLock=false end
function searchEnemy(a,b)if b==""then g.alertSuspend:showAlert(lang"mineCs_25")return false end for c,d in ipairs(a._mainData.enemyData)do if b==d.uname then local e={}e[1]=d return e end end g.alertSuspend:showAlert(lang"mineCs_26")return false end
function onGetPageInfo(a,b)if type(b)~="table"then return end for c,d in pairs(b)do for e,f in pairs(d)do a:processMineData(f)end end for h,i in pairs(b)do local j=g.databaseManager.mineCsPageReader:getRowById(h)local k=j.field local l=j.page_order if a._pageConfigData[k][l]==nil then local m=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d" and page_order = "%d"',k,l))a._pageConfigData[k][l]=g.databaseManager.mineCsPageReader:getRowById(m[1])end local n=a._pageConfigData[k][l]local o={}for p,q in pairs(n)do o[p]=q end for r,s in ipairs(i)do o[s.position]=s o[s.position].templateId=n.mine_ids[s.position]end for t=1,#(n.mine_ids)do if o[t]==nil then local u={page=tonumber(h),position=t,server_id=0,pid=0,begin_time=0,extend_num=0,templateId=n.mine_ids[t],guild_id=0,guild="",bonus=0}o[t]=u end end a._pageData[k][l]=o end end
function jumpToPage(a,b,c,d,e)if e==true then a._tmpData.isTouchJump=true else a._tmpData.isTouchJump=false end local f=a._tmpData.pos if b==f[1]and c==f[2]then if d then d()end return end local h=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d" and page_order = "%d"',b,c))if a._pageData[b][c]==nil then g.network:sendMsg(g.netConst.CS_MINECS_GET_PAGE_INFO,function(e)a:onJumpToPage(e,b,c,d)end,{h[1]})else a:moveToPage(b,c,d)end end
_B(_M,"onJumpToPage",3015)
function moveToPage(a,b,c,d)local e=true if b~=a._tmpData.pos[1]then e=false end a._tmpData.pos={b,c,nil}local f=a._pageData[b][c]sendNotification(g.noteConst.MINECS_REMOVE_FIND_COMP)sendNotification(g.noteConst.MINECS_REFRESH_PAGE,{notChgField=e,data=f})a._tmpData.isTouchJump=false if d then d()end end
function jumpToAndOpenMine(a,b)local c=g.databaseManager.mineCsPageReader:getRowById(b.page)local d,e=c.field,c.page_order local f=function()g.moduleManager.open(g.panelNameConst.mineCsPropPanel,a._pageData[d][e][b.position])end jumpToPage(a,d,e,f)end
_B(_M,"handleLessTime",6299)
function getTotleCaptureTime(a)local b=a._mainData.capture_time for c,d in ipairs(a._mainData.selfInfo)do if g.util:isMeBySidAndPid(d.pid,d.server_id)then b=b+g.timeManager:getServerTime()-d.begin_time end end return b end
function checkRedPointAndNotice(a)local b=a._mainData.selfInfo[1]local c=1 if g.util:isMeBySidAndPid(b.pid,b.server_id)then local d=a._propConfigData[b.templateId]local e,f=a:handleLessTime(b.begin_time,d.default_time,d.final_protect_time,b.extend_num)if e==MINESTATE_NONE then c=true else c=false end else c=true end MineCsData:setRedPoint(c)MineCsData:setMineNotice(c)end
function getPageGuildInfo(a,b)local c={}local d={}for e=1,#b do local f=b[e]local g=a._propConfigData[f.templateId]local h,i=a:handleLessTime(f.begin_time,g.default_time,g.final_protect_time,f.extend_num)if h~=MINESTATE_NONE then if f.guild_id~=0 then local j if not c[f.guild_id]then c[f.guild_id]={}end local k=c[f.guild_id]if k[f.group_id]then k[f.group_id].num=k[f.group_id].num+1 else k[f.group_id]={num=1,guild_id=f.guild_id,group_id=f.group_id,guild_icon=f.guild_icon,guild=f.guild}end end end end for l,m in pairs(c)do for n,o in pairs(m)do if o.num>2 then table.insert(d,o)end end end local p=function(a,b)return a.num>b.num end table.sort(d,p)return d end
function calcuRewardPerHour(a,b,c)local d,e=a:getActMultiple()return b*.06667*d,e or""end
function getActMultiple(a)local b=1 local c=0 local d=0 local e=1 local f e=e+g.mainData.halidomData:getSystemAttr(4)/10000 return e end
function getGuildBonusData(a,b,c)for d,e in ipairs(a._tmpData.bonusGuild)do if e.guild_id==b and e.group_id==c then return e end end end
_B(_M,"getMyPageByField",7133)
function processMineData(a,b)local c=b.va_extra b.uname=c.uname b.level=c.level b.quality=c.quality b.dress_id=c.dressId b.fight_force=c.fightForce b.guild=c.guildName b.guild_icon=c.guildIcon b.uid=c.uid b.utid=c.utid b.bonus=c.bonus b.va_extra=nil end end)
_R("game/modules/mineCs/MineCsReportPanel",function(...) module(...,_SU"BasePanel",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MineReportItem=_RM"mineCs.component.MineCsReportItem"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
MineCsProxy:sendGetAllReport(
function()
a:initPanel()
end
)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_mineCs_reportPanel")
a:addWidget(a.panel)
regNotification(g.noteConst.MINECS_REFRESH_REPORT_PANEL,a.onRefreshReport,a)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_report")
b:setBounceEnabled(true)
a.reportLVA=ListViewWithBaseCellAdapter:new()
a.reportLVA:regUI(b,MineReportItem,160,10,1,755,0)
local c=function(a,b)
if b==SCROLLVIEW_EVENT_BOUNCE_BOTTOM then
MineCsProxy:refreshReport()
end
end
a.reportLVA:regScorllViewEventCb(c)
a:onRefreshReport()
end
function onRefreshReport(a)a.reportLVA:resetData(MineCsProxy._reportData)end
function getName(a)return g.panelNameConst.mineCsReportPanel end
function clear(a)
removeNotification(g.noteConst.MINECS_REFRESH_REPORT_PANEL,a)
if a.reportLVA then
a.reportLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/mineCs/MineCsScene",function(...) module(...,_SU"BaseScene",_PS)MineCsProxy=_RM("mineCs.MineCsProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ScrollViewAdapter=require"ui.ScrollViewAdapter"BroadcastView=_RM"main.broadcast.BroadcastView"PageNavigator=require"ui.PageNavigatorUI"ListViewWithPageNavigatorAdapter=require"ui.listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"TabButtonList=require"ui.TabButtonList"EditBox=require"ui.EditBox"MineGuildBonusItem=_RM"mineCs.component.MineCsGuildBonusItem"MinePageMineItem=_RM"mineCs.component.MineCsPageMineItem"MineMyMineItem=_RM"mineCs.component.MineCsMyMineItem"MineIconItem=_RM"mineCs.component.MineCsIconItem"BarrageProxy=_RM("barrage.BarrageProxy"):ins()Counter=_RS"counter.Counter"UIEffectUtil=require"ui.UIEffectUtil"RichTextConst=g.richTextConst MAP_SIZE={1136,768}GUILD_COMP_SIZE={300,100}MINEPOSCONST={{x=297,y=379},{x=696,y=380},{x=491,y=227},{x=299,y=129},{x=698,y=126},{x=684,y=662},{x=222,y=418},{x=616,y=214},{x=1080,y=456}}FINDCOMPCONST={panel={x=986,y=80},btn={y=10,w=80,h=80,gap=10}}GUILDINFOPOSCONST={{x=550,y=5},{x=550,y=-18}}MYMINECONST={x=165,y=506,w=90,h=80,gap=10}RESBARCONST={x=40,y=350}FIELDNUMCONST=MineCsProxy.FIELDNUMCONST CAPTURENUMCONST=MineCsProxy.CAPTURENUMCONST RES_CONST=MineCsProxy.RES_CONST
function ctor(a,b)super.ctor(a,options)a.initData=b or{field=1,page=0}a.counter=Counter:new()a.counter:init(2,function()a:setDataToUI()end)local c=function()MineCsProxy:_myGetData(function()a.counter:getReady()end,a.initData.field,a.initData.page)end MineCsProxy:checkDataAvialable(c)end
_B(_M,"initUI",3295)
function initComp(a)a.pageMines={}a.myMines={}a.fieldBtnsList=TabButtonList:new()a.fieldBtnsList:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}a.fieldBtns={}for c=1,FIELDNUMCONST do a.fieldBtns[c]=a.uiPanel:getUIByName(string.format("Button_field%d",c))a.fieldBtns[c]:setVisible(false)a.fieldBtns[c]:setTitleOffsetPosition(ccp(0,0))b[a.fieldBtns[c]]=function()a:fieldTabsHandler(c)end end a.fieldBtnsList:setButtons(b)a.fieldBtnsList:setAllDefaultSound()a.leftBtn=a.uiPanel:getUIByName"Button_left"a.rightBtn=a.uiPanel:getUIByName"Button_right"a.barrageBtn=a.uiPanel:getUIByName"Button_barrage"a.enemyBtn=a.uiPanel:getUIByName"Button_enemy"a.techBtn=a.uiPanel:getUIByName"Button_tech"a.guildSearchBtn=a.uiPanel:getUIByName"Button_guildSearch"a.enemyRP=a.uiPanel:getUIByName"Image_enemyRedP"a.techRP=a.uiPanel:getUIByName"Image_techRedP"a.barrageBtn:setTouchEnabled(false)a.pageLV=a.uiPanel:getUIByName"ListView_page"a.topPnl=a.uiPanel:getUIByName"Panel_top"a.bottomPnl=a.uiPanel:getUIByName"Panel_bottom"a.goldCompImg=a.uiPanel:getUIByName"Image_goldBg"a.goldLab=a.uiPanel:getUIByName"Label_gold"a.guildCompImg=a.uiPanel:getUIByName"Image_guildComp"a.guildCompPnl=a.uiPanel:getUIByName"Panel_guildComp"a.guildCompClipPnl=a.uiPanel:getUIByName"Panel_guildCompClip"a.guildTipsImg=a.uiPanel:getUIByName"Image_guildTips"a.bonusGuildLV=a.uiPanel:getUIByName"ListView_bonusGuild"a.guildCompBtn=a.uiPanel:getUIByName"Button_guildComp"a.formationBtn=a.uiPanel:getUIByName"Button_formation"a:initQJComp()a.firstPBtn:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)a.lastPBtn:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)a.jumpBtn:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)a:addSceneTX()for d=1,5 do a.pageMines[d]=MinePageMineItem:new(d)a.pageMines[d]:setPosition(ccp(MINEPOSCONST[d].x,MINEPOSCONST[d].y))a.mapPanel:addChild(a.pageMines[d])a.pageMines[d]:setVisible(false)end a.bonusGuildLV:setBounceEnabled(false)a.bonusGuildLVA=ListViewWithBaseCellAdapter:new()a.bonusGuildLVA:regUI(a.bonusGuildLV,MineGuildBonusItem,GUILD_COMP_SIZE[2],0,1,GUILD_COMP_SIZE[1],0)a.pageLV:setBounceEnabled(false)a.pageNavigator=PageNavigator:new()a.pageNavigator:regUI(a.uiPanel:getUIByName"Button_leftPage",a.uiPanel:getUIByName"Button_rightPage",nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)local e=MYMINECONST local f=CAPTURENUMCONST*e.w+(CAPTURENUMCONST-1)*e.gap for h=1,CAPTURENUMCONST do a.myMines[h]=MineMyMineItem:new()a.myMines[h]:setPosition(ccp(e.x-f/2+(h-1)*(e.w+e.gap),e.y-e.h/2))a.uiPanel:addChild(a.myMines[h])end a.uiPanel:addEvent(a:createTabEvent())a.uiPanel:addTouchBeginSoundMap(a:createTabSound())AudioEngine.playEffectByID(g.soundConst.SOUND_MINE_BACKGROUND)end
function setDataToUI(a)local b=function()if not tolua.isnull(a.barrageBtn)then a.barrageBtn:setTouchEnabled(true)end end BarrageProxy:enterRoom(MineCsProxy._mainData.room_id,b)UIEffectUtil:playFloat(a.leftBtn,ccp(12,0),ccp(-12,0),1)UIEffectUtil:playFloat(a.rightBtn,ccp(-12,0),ccp(12,0),1)a.pageLVA=ListViewWithPageNavigatorAdapter:new()a.pageLVA:regInfo(a.pageLV,a.pageNavigator,6,MineIconItem,100,0)a.pageLVA:resetMoveTime(.3)a.pageLVA:setTouchEndSmoothMove(true)a.broadcastView=BroadcastView:new{scene=g.sceneNameConst.mineCsScene}a.broadcastView:setPosition(ccp(218,475))a.uiPanel:addChild(a.broadcastView)a:refreshGoldComp()a:onNewEnemyAppear()local c=MineCsProxy._tmpData.pos a:onRefreshPage{data={notChgField=false,data=MineCsProxy._pageData[c[1]][c[2]]}}a:onTechChg()for d=1,CAPTURENUMCONST do a.myMines[d]:setData(MineCsProxy._mainData.selfInfo[d])end a:regNote()a.counter=nil a:_startMotion()MineCsProxy.b_inMine=true a:sceneReady()end
function _startMotion(a)a:setTouchEnabled(true)end
function initQJComp(a)a.firstPBtn=a.uiPanel:getUIByName"Button_firstPage"a.lastPBtn=a.uiPanel:getUIByName"Button_lastPage"a.jumpBtn=a.uiPanel:getUIByName"Button_jump"a.inputPageImg=a.uiPanel:getUIByName"Image_inputPage"local b=CCSizeMake(80,50)local c=CCSizeMake(b.width,b.height)a.inputPage=EditBox:new(c,nil,true)a.inputPage:setText""a.inputPage:setFont("FZY4JW—GB1-0.ttf",24)a.inputPage:setMaxLength(3)a.inputPage:setAnchorPoint(CCPoint(.5,.5))a.inputPage:setPosition(ccp(0,0))a.inputPageImg:addNode(a.inputPage)a.inputPage:setTouchPriority(a:getTouchPriority()-1)end
function createTabEvent(a)local b={}b.Button_close=function()MineCsProxy:leaveMine()end b.Button_shop=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_SOLO)end b.Button_enemy=function()g.mainData.mineData.bNewEnemy=false g.moduleManager.open(g.panelNameConst.mineCsEnemyPanel)end b.Button_guildSearch=function()g.moduleManager.open(g.panelNameConst.mineCsGuildSearchPanel)end b.Button_find=function()a:quickFindHandler()end b.Button_tech=function()g.moduleManager.open(g.panelNameConst.mineCsTechPanel)end b.Button_report=function()g.moduleManager.open(g.panelNameConst.mineCsReportPanel)end b.Button_barrage=function()g.moduleManager.open(g.panelNameConst.barragePanel,{roomId=MineCsProxy._mainData.room_id})end b.Button_guildComp=function()local b if a.guildCompState==1 then b=2 else b=1 end a:setGuildCompState(b)end b.Button_left=function()local a=MineCsProxy._tmpData.pos MineCsProxy:jumpToPage(a[1],a[2]-1)end b.Button_right=function()local a=MineCsProxy._tmpData.pos MineCsProxy:jumpToPage(a[1],a[2]+1)end b.Button_formation=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b.Button_firstPage=function()local a=MineCsProxy._tmpData.pos MineCsProxy:jumpToPage(a[1],1)end b.Button_lastPage=function()local a=MineCsProxy._tmpData.pos local b=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d"',a[1]))local c=#b MineCsProxy:jumpToPage(a[1],c)end b.Button_jump=function()local b=MineCsProxy._tmpData.pos local c=tonumber(a.inputPage:getText())local d=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d"',b[1]))local e=#d if c then if c<1 then c=1 end if c>e then c=e end MineCsProxy:jumpToPage(b[1],c)else g.alertSuspend:showAlert(lang"translate_961")end a.inputPage:setText""end return b end
function createTabSound(a)local b={}b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_shop=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_enemy=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_guildSearch=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_find=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_tech=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_report=g.soundConst.SOUND_TASK b.Button_barrage=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_guildComp=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_firstPage=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_lastPage=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_jump=g.soundConst.SOUND_CHANGE_PAGE_BTN return b end
function addSlidePanelScript(a)local b local c local function d(a,d)if d==TOUCH_EVENT_BEGAN then b=TOUCH_EVENT_BEGAN local e=tolua.cast(a:getTouchStartPos(),"CCPoint")c=e.x elseif d==TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED elseif d==TOUCH_EVENT_ENDED then if b==TOUCH_EVENT_MOVED then local f=tolua.cast(a:getTouchEndPos(),"CCPoint")local g=f.x-c if g<-50 then local h=MineCsProxy._tmpData.pos MineCsProxy:jumpToPage(h[1],h[2]+1)elseif g>50 then local i=MineCsProxy._tmpData.pos MineCsProxy:jumpToPage(i[1],i[2]-1)end end b=nil c=nil else if b==TOUCH_EVENT_MOVED then local j=tolua.cast(a:getTouchEndPos(),"CCPoint")local k=j.x-c if k<-50 then local l=MineCsProxy._tmpData.pos MineCsProxy:jumpToPage(l[1],l[2]+1)elseif k>50 then local m=MineCsProxy._tmpData.pos MineCsProxy:jumpToPage(m[1],m[2]-1)end end b=nil c=nil end end a.slidePnl:setTouchEnabled(false)end
function fieldTabsHandler(a,b)local c=MineCsProxy:getMyPageByField(b)if c==0 then c=1 end MineCsProxy:jumpToPage(b,c)end
function quickFindHandler(a)if MineCsProxy._tmpData.isQuickFindShow==false then a.findComps={}a.findComps.item={}local b=MineCsProxy._pageConfigData[MineCsProxy._tmpData.pos[1]].possibleMine local c=#b local d=FINDCOMPCONST.panel local e=FINDCOMPCONST.btn a.findComps.closeBg=Layout:create()a.findComps.closeBg:setSize(g.config.designSize)a.findComps.closeBg:setTouchEnabled(true)a.findComps.closeBg:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then a:onRemoveFindComp()end end)a.uiPanel:addChild(a.findComps.closeBg)g.util:adapterNodePosition(a.findComps.closeBg,false)local f=ImageView:create()f:loadTexture(string.format("%sbg/public_bg_qipaotanchu.png",g.resPathConst.PublicSource))f:setScale9Enabled(true)f:setCapInsets(CCRect(40,15,2,2))f:setAnchorPoint(ccp(1,0))f:setPosition(ccp(d.x,d.y))f:setSize(CCSize(c*e.w+(c+1)*e.gap,e.h+2*e.gap))f:ignoreContentAdaptWithSize(false)f:setTouchEnabled(true)a.findComps.bg=f a.findComps.closeBg:addChild(f)for h=1,c do local i=ImageView:create()local j=MineCsProxy._propConfigData[b[h]]i:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,j.icon))i:setPosition(ccp(-(e.gap+(e.w+e.gap)*(j.search_weight-.5)),e.y+e.gap+e.h/2))i:setSize(CCSize(e.w,e.h))i:ignoreContentAdaptWithSize(false)i:setTouchEnabled(true)i:addTouchEventListener(function(a,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif c==TOUCH_EVENT_ENDED then MineCsProxy:quickFind(b[h])end end)a.findComps.bg:addChild(i)a.findComps.item[h]=i end MineCsProxy._tmpData.isQuickFindShow=true else a:onRemoveFindComp()end end
function getName(a)return g.sceneNameConst.mineCsScene end
function onRefreshPage(a,b)local c=b.data.data local d=b.data.notChgField a:refreshGuildComp(c)local e=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d"',c.field))local f=#e for h=1,5 do a.pageMines[h]:setData(c[h])a.pageMines[h]:setVisible(true)end if c.page_order==1 then a.leftBtn:setVisible(false)a.leftBtn:setTouchEnabled(false)a.rightBtn:setVisible(true)a.rightBtn:setTouchEnabled(true)elseif c.page_order==f then a.leftBtn:setVisible(true)a.leftBtn:setTouchEnabled(true)a.rightBtn:setVisible(false)a.rightBtn:setTouchEnabled(false)else a.leftBtn:setVisible(true)a.leftBtn:setTouchEnabled(true)a.rightBtn:setVisible(true)a.rightBtn:setTouchEnabled(true)end if d~=true then local i=g.databaseManager.mineCsPageReader:getIdsByConditionStr(string.format('field = "%d"',c.field))a.pageLVA:refreshData(i)a.pageNavigator:regPageInfo(#i-5,6)a.fieldBtnsList:setDefaultSelect(a.fieldBtns[MineCsProxy._tmpData.pos[1]])end if MineCsProxy._tmpData.isTouchJump~=true then a.pageLVA:resetPage(c.page_order+5)a.pageLVA:selectedIndex(c.page_order,false)end end
function onRemoveFindComp(a)if MineCsProxy._tmpData.isQuickFindShow==true then a.findComps.closeBg:removeFromParentAndCleanup(true)a.findComps=nil MineCsProxy._tmpData.isQuickFindShow=false end end
function onRefreshMyMine(a,b)a.myMines[b.data]:setData(MineCsProxy._mainData.selfInfo[b.data])end
function onTechChg(a)local b=math.floor(MineCsProxy._tmpData.captureTime/3600)local c=false for d,e in ipairs(MineCsProxy._techData)do if e.open~=1 and b>=e.hours_require then c=true end end a.techRP:setVisible(c)end
function createMapComp(a)local b=a:getTouchPriority()local c=ScrollViewAdapter:new()local d=g.config.designSize.width local e=g.config.designSize.height a.mapTG=TouchGroup:create()a.mapPanel=g.baseJsonUI:new"UI_mineCs_map"a.mapTG:addWidget(a.mapPanel)local f=0 local h=d local i=MAP_SIZE[1]if g.layerManager.is_need_selfAdaptation_bg then h=d*g.layerManager.selfAdaptation_scaleX f=(d-h)/2 a.mapPanel:setScaleX(g.layerManager.selfAdaptation_scaleX)i=i*g.layerManager.selfAdaptation_scaleX end a.mapPanel:setPosition(ccp((d-MAP_SIZE[1])/2,(128+e-MAP_SIZE[2])/2))a.mapTG:setContentSize(CCSize(i,e))c:regInfo(a.mapTG,h,e,b,1,1)c:setPositionX(f)a.scrollLayer=c:getScrollLayer()a:addChild(c,1)a.uiTG=TouchGroup:create()a.uiTG:setTouchPriority(b-3)a:addChild(a.uiTG,3)a.uiPanel=g.baseJsonUI:new"UI_mineCs_main"a.uiTG:addWidget(a.uiPanel)a.scrollLayer:setContentOffset(ccp(0,0))a.scrollLayer:setZoomScale(1)end
function enterShow(a,b)super.enterShow(a)a:initUI()end
function clear(a)MineCsProxy.b_inMine=false BarrageProxy:leaveRoom()a:removeNote()if a.pageLVA then a.pageLVA:dispose()end a.broadcastView:dispose()for b,c in ipairs(a.pageMines)do c:dispose()c=nil end for d,e in ipairs(a.myMines)do e:dispose()e=nil end a:removeRes()super.clear(a)end
_B(_M,"setTouchPriorityForSelf",3736)
function refreshGuildComp(a,b)local c=MineCsProxy._tmpData c.bonusGuild=MineCsProxy:getPageGuildInfo(b)local d=#c.bonusGuild a.bonusGuildLV:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]*d))if d~=0 then a.guildCompPnl:setVisible(true)a.guildTipsImg:setVisible(false)a.bonusGuildLVA:resetData(c.bonusGuild)else a.guildCompPnl:setVisible(false)a.guildTipsImg:setVisible(true)end a:setGuildCompState(1)end
function setGuildCompState(a,b)local c=MineCsProxy._tmpData.bonusGuild local d=#c if b==1 then a.guildCompImg:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]))a.bonusGuildLV:setPosition(ccp(0,-GUILD_COMP_SIZE[2]*(d-1)))a.guildCompPnl:setPosition(ccp(0,-GUILD_COMP_SIZE[2]))a.guildCompClipPnl:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]))a.guildCompBtn:setScaleY(1)else a.guildCompImg:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]*d))a.bonusGuildLV:setPosition(ccp(0,0))a.guildCompPnl:setPosition(ccp(0,-GUILD_COMP_SIZE[2]*d))a.guildCompClipPnl:setSize(CCSize(GUILD_COMP_SIZE[1],GUILD_COMP_SIZE[2]*d))a.guildCompBtn:setScaleY(-1)end a.guildCompState=b end
function refreshGoldComp(a)local b=g.mainData.userdata a.goldLab:setText(string.format("%d",b.gold))end
_B(_M,"onNewEnemyAppear",1397)
function regNote(a)regNotification(g.noteConst.MINECS_REFRESH_PAGE,a.onRefreshPage,a)regNotification(g.noteConst.MINECS_REFRESH_MY_MINE,a.onRefreshMyMine,a)regNotification(g.noteConst.MINECS_REMOVE_FIND_COMP,a.onRemoveFindComp,a)regNotification(g.noteConst.MINECS_REFRESH_TECH_PANEL,a.onTechChg,a)g.mainData.userdata:bindSetter("gold",a.refreshGoldComp,a)g.mainData.mineData:bindSetter("bNewEnemy",a.onNewEnemyAppear,a)end
function removeNote(a)removeNotification(g.noteConst.MINECS_REFRESH_PAGE,a)removeNotification(g.noteConst.MINECS_REFRESH_MY_MINE,a)removeNotification(g.noteConst.MINECS_REMOVE_FIND_COMP,a)removeNotification(g.noteConst.MINECS_REFRESH_TECH_PANEL,a)g.mainData.userdata:unbindSetter("gold",a)g.mainData.mineData:unbindSetter("bNewEnemy",a)end
_B(_M,"backScene",1203)
function loadRes(a)local b=RES_CONST.ARM_PATH g.assetManager:loadRes(string.format("%s%s",b,RES_CONST.AURA_UP_ARM))g.assetManager:loadRes(string.format("%s%s",b,RES_CONST.AURA_DOWN_ARM))g.assetManager:loadRes(string.format("%s%s",b,RES_CONST.SCENE_UP_ARM))end
function removeRes(a)local b=RES_CONST.ARM_PATH g.assetManager:removeRes(string.format("%s%s",b,RES_CONST.AURA_UP_ARM))g.assetManager:removeRes(string.format("%s%s",b,RES_CONST.AURA_DOWN_ARM))g.assetManager:removeRes(string.format("%s%s",b,RES_CONST.SCENE_UP_ARM))end
function addSceneTX(a)local b a.sceneUpArm=CCArmature:create(RES_CONST.SCENE_UP_ARM)b=a.sceneUpArm:getAnimation()b:play(RES_CONST.SCENE_UP_ARM)a.uiPanel:addNode(a.sceneUpArm)a.sceneUpArm:setPosition(ccp(568,384))end
function getGuideName(a)return"MineScene"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)a._guideDto=b local c if b.subFlag==2 then a:nextGuide()return end a:_guideLogic(cell:getGuideBtn())end
_B(_M,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/mineCs/MineCsTechPanel",function(...) module(...,_SU"BasePanel",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MineTechItem=_RM"mineCs.component.MineCsTechItem"
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
MineCsProxy:getTechInfo(
function()
a:initPanel()
end
)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_mineCs_techPanel")
a:addWidget(a.panel)
regNotification(g.noteConst.MINECS_REFRESH_TECH_PANEL,a.onTechChg,a)
a:initComp()
a:setBlackBg()
end
function initComp(a)
a.captureTime=a.panel:getUIByName("Label_captureTime")
a.effect=a.panel:getUIByName("Label_effect")
a.backBtn=a.panel:getUIByName("Button_back")
local b=a.panel:getUIByName("ListView_tech")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.techLVA=ListViewWithBaseCellAdapter:new()
a.techLVA:regUI(b,MineTechItem,160,0,2,470,0)
a.techLVA:resetData(MineCsProxy._techData)
a:onTechChg()
a.captureTime:setText(string.format(lang("mineCs_1"),math.floor(MineCsProxy._tmpData.captureTime/3600)))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",2599,"createTabSound",1920)
function onTechChg(a)
local b=0
for c,d in ipairs(MineCsProxy._techData)do
if d.open==1 then
b=b+d.bonus
end
end
a.effect:setText(string.format("%d%%",b/100))
end
function getName(a)return g.panelNameConst.mineCsTechPanel end
function clear(a)
removeNotification(g.noteConst.MINECS_REFRESH_TECH_PANEL,a)
if a.techLVA then
a.techLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/mineCs/MineCsTechPopPanel",function(...) module(...,_SU"BasePanel",_PS)UIEffectUtil=require"ui.UIEffectUtil"FrameRate=UIEffectUtil.FrameRate _info=nil
_B(_M,"clear",1642,"removeRes",1086,"loadRes",1083,"ctor",4662)
function initLayout(a)a._panel=g.baseJsonUI:new"UI_mineCs_techPop"a._panel:addEvent(a:createEventTab())a:addWidget(a._panel)a:setBlackBg()a._name=a._panel:getUIByName"Label_name"a._value=a._panel:getUIByName"Label_value"a.backArmPnl=a._panel:getUIByName"Panel_backArm"a.bgImg=a._panel:getUIByName"Image_bg"end
_B(_M,"updateValue",3694,"playPanelEffect",7909,"playLabelEffect",6324,"playSignalLabelAction",7650,"createEventTab",533)
function getName(a)return g.panelNameConst.mineCsTechPopPanel end end)
_R("game/modules/mineCs/component/MineCsEnemyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_mineCs_enemyItem")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.levelLab=a.panel:getUIByName("Label_level_num")
a.FCLab=a.panel:getUIByName("Label_zhanli_num")
a.guildLab=a.panel:getUIByName("Label_guildName")
a.attackNumLab=a.panel:getUIByName("Label_attackNum")
a.mineImg=a.panel:getUIByName("Image_mine")
a.headPnl=a.panel:getUIByName("Panel_head")
a.goBtn=a.panel:getUIByName("Button_go")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=MineCsProxy._propConfigData[b.templateId]
if a.headImg then
a.headImg:removeFromParentAndCleanup(true)
a.headImg=nil
end
a.headImg=g.userHeadManager:failedGet(b.utid,100,100,b.quality,b.dress_id)
a.headPnl:addNode(a.headImg)
a.nameLab:setText(string.format("%s.s%d",b.uname,b.a_server_id%10000))
a.levelLab:setText(b.level)
a.FCLab:setText(b.fight_force)
a.guildLab:setText(b.guild)
a.attackNumLab:setText(b.attack_num)
a.mineImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.icon))
a.goBtn:addTouchEventListener(
function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
elseif c==TOUCH_EVENT_ENDED then
local d=g.databaseManager.mineCsPageReader:getRowById(a.data.page)
local e,f=d.field,d.page_order
local h=a.data.position
local i=function()
g.moduleManager.close(g.panelNameConst.mineCsEnemyPanel)
g.moduleManager.open(g.panelNameConst.mineCsPropPanel,MineCsProxy._pageData[e][f][h])
end
MineCsProxy:jumpToPage(e,f,i)
end
end
)
end
_B(_M,"dispose",3078) end)
_R("game/modules/mineCs/component/MineCsGuildBonusItem",function(...) module(...,_SU"BaseListViewCell",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_mineCs_guildCompItem")
a:addChild(a.panel)
a.guildImg=a.panel:getUIByName("Image_guild")
a.guildNameLab=a.panel:getUIByName("Label_guildName")
a.peopleNumImg=a.panel:getUIByName("Image_peopleNum")
a.guildBonusImg=a.panel:getUIByName("Image_guildBonus")
end
function setData(a,b,c)
super.setData(a,b,c)
a.guildNameLab:setText(b.guild)
a.guildImg:loadTexture(g.databaseManager.clanIconReader:getIconPathById(b.guild_icon))
a.peopleNumImg:loadTexture(string.format("%smineCs/mineCs_people%d.png",g.resPathConst.UiSource,b.num))
a.guildBonusImg:loadTexture(string.format("%smineCs/mineCs_bonus%d.png",g.resPathConst.UiSource,MineCsProxy.guild_add[b.num]/100))
end end)
_R("game/modules/mineCs/component/MineCsGuildSearchItem",function(...) module(...,_SU"BaseListViewCell",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_mineCs_guildSearchItem")
a:addChild(a.panel)
a.numberLab=a.panel:getUIByName("Label_number")
a.pageLab=a.panel:getUIByName("Label_page")
a.goButton=a.panel:getUIByName("Button_go")
end
function setData(a,b)
local c=g.databaseManager.mineCsPageReader:getRowById(b.page)
a.pageLab:setText(string.format(lang("mineCs_27"),c.page_order))
a.numberLab:setText(string.format(lang("mineCs_28"),b.num))
a.goButton:addTouchEventListener(
function(a,b)
if b==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
elseif b==TOUCH_EVENT_ENDED then
local d=function()
g.moduleManager.close(g.panelNameConst.mineCsGuildSearchPanel)
end
MineCsProxy:jumpToPage(c.field,c.page_order,d)
end
end
)
end
_B(_M,"dispose",224) end)
_R("game/modules/mineCs/component/MineCsIconItem",function(...) module(...,_SU"BaseListViewCell",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSizeMake(70,70))
a:setTouchEnabled(true)
a.panel=g.baseJsonUI:new("UI_mineCs_iconItem")
a:addChild(a.panel)
a.bgImg=a.panel:getUIByName("Image_bg")
a.pageLab=a.panel:getUIByName("Label_page")
end
_B(_M,"setData",5913)
function setSelected(a)
super.setSelected(a)
a.bgImg:loadTexture(string.format("%smineCs/mineCs_barItem2.png",g.resPathConst.UiSource))
a.pageLab:setColor(ccc3(0xff,0xff,0xff))
MineCsProxy:jumpToPage(MineCsProxy._tmpData.pos[1],a.index,nil,true)
end
function cancelSelected(a)
super.cancelSelected(a)
a.bgImg:loadTexture(string.format("%smineCs/mineCs_barItem1.png",g.resPathConst.UiSource))
a.pageLab:setColor(ccc3(0xec,0xd7,0xb7))
end end)
_R("game/modules/mineCs/component/MineCsMyMineItem",function(...) module(...,_SU"BaseUI",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
MINESTATE_CAPTURE=MineCsProxy.MINESTATE_CAPTURE
MINESTATE_SETTLE=MineCsProxy.MINESTATE_SETTLE
MINESTATE_NONE=MineCsProxy.MINESTATE_NONE
function ctor(a,b)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_mineCs_myMineItem")
a:addChild(a.panel)
a.settleLab=a.panel:getUIByName("Label_settle")
a.infoLab=a.panel:getUIByName("Label_info")
a.bgImg=a.panel:getUIByName("Image_bg")
g.util.addLabelStrokeHex(a.settleLab,"000000",1)
g.util.addLabelStrokeHex(a.infoLab,"000000",1)
end
function setData(a,b)
if a.timeLabA~=nil then
a.timeLabA:dispose()
a.timeLabA=nil
end
if g.util:isMeBySidAndPid(b.pid,b.server_id)then
local c=MineCsProxy._propConfigData[b.templateId]
local d,e=MineCsProxy:handleLessTime(b.begin_time,c.default_time,c.final_protect_time,b.extend_num)
if d==MINESTATE_NONE then
a:setNoneProp()
else
a.panel:setTouchEnabled(true)
a.bgImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))
a.timeLabA=LessTimeLabelAdapter:new()
a.timeLabA:regInfo(a.infoLab,nil,nil,function()a:setData(b)end,nil)
a.timeLabA:setLessTime(e)
if d==MINESTATE_CAPTURE then
a.settleLab:setText("")
elseif d==MINESTATE_CAPTURE then
a.settleLab:setText(lang("mineCs_29"))
end
end
else
a:setNoneProp()
end
a.panel:addTouchEventListener(
function(a,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
elseif c==TOUCH_EVENT_ENDED then
MineCsProxy:jumpToAndOpenMine(b)
end
end
)
end
function setNoneProp(a)
a.bgImg:loadTexture(string.format("%smineCs/mineCs1.png",g.resPathConst.Icon))
a.infoLab:setText(lang("mineCs_30"))
a.settleLab:setText("")
a.panel:setTouchEnabled(false)
end
_B(_M,"createInstance",199,"dispose",3203) end)
_R("game/modules/mineCs/component/MineCsPageMineItem",function(...) module(...,_SU"BaseUI",_PS)MineCsProxy=_RM("mineCs.MineCsProxy"):ins()LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"RichTextConst=g.richTextConst UIEffectUtil=require"ui.UIEffectUtil"RES_CONST=MineCsProxy.RES_CONST HEAD_POS={30,150}NOTE_USERHEAD="mine.userHead_%d"MINE_TX_DIC={}MINE_TX_DIC[5]=RES_CONST.HJ_MINE_ARM MINE_TX_DIC[6]=RES_CONST.HBS_MINE_ARM MINE_TX_DIC[9]=RES_CONST.HJ_MINE_ARM MINE_TX_DIC[10]=RES_CONST.HBS_MINE_ARM MINE_TX_DIC[11]=RES_CONST.ZS_MINE_ARM
function ctor(a,b)super.ctor(a)a.pos=b a.panel=g.baseJsonUI:new"UI_mineCs_pageMineItem"a:addChild(a.panel)a.emptyLab=a.panel:getUIByName"Label_isEmpty"a.headPnl=a.panel:getUIByName"Panel_head"a.nameLab=a.panel:getUIByName"Label_name"a.levelLab=a.panel:getUIByName"Label_level"a.guildLab=a.panel:getUIByName"Label_guild"a.FCLab=a.panel:getUIByName"Label_FC"a.userInfoPnl=a.panel:getUIByName"Panel_userInfo"a.guildBonusImg=a.panel:getUIByName"Image_guildBonus"a.backPnl=a.panel:getUIByName"Panel_back"a.bgImg=a.panel:getUIByName"Image_bg"a.mineNameImg=a.panel:getUIByName"Image_mine_name"g.util.addLabelStrokeHex(a.nameLab,"000000",1)g.util.addLabelStrokeHex(a.levelLab,"000000",1)g.util.addLabelStrokeHex(a.FCLab,"000000",1)g.util.addLabelStrokeHex(a.emptyLab,"000000",1)g.util.addLabelStrokeHex(a.guildLab,"000000",1)a.guildLab:setColor(ccc3(0xff,0xff,0xff))if a.pos~=3 then a.scale=.8 else a.scale=1 end a.bgImg:setScale(a.scale)a:addTX()end
function setData(a,b)if a.timer~=nil then g.timerManager:removeTimer(a.timer)a.timer=nil end a:removeHeadNote()local c=MineCsProxy._propConfigData[b.templateId]a.bgImg:loadTexture(string.format("%smineCs/%s.png",g.resPathConst.UiSource,c.scene_image))a.mineNameImg:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,c.mine_word_name))if b.pid~=0 then local d,e=MineCsProxy:handleLessTime(b.begin_time,c.default_time,c.final_protect_time,b.extend_num)if d==MINESTATE_NONE then a:setNoneProp()else local f={}local h=ImageView:create()h:loadTexture(string.format("%sicon/public_icon_LV.png",g.resPathConst.PublicSource))h:setAnchorPoint(ccp(0,0))h:setPosition(ccp(0,0))h:setSize(CCSize(27,18))h:ignoreContentAdaptWithSize(false)local i={type=RichTextConst.TYPE_CUSTOM,node=h}table.insert(f,i)local j=g.baseNumberImage:new(g.numberImageConst.LV_TYPE,-1)j:setText(b.level)i={type=RichTextConst.TYPE_CUSTOM,node=j}table.insert(f,i)local k=Label:create()k:setText(string.format("%s.s%d",b.uname,b.server_id%10000))k:setFontSize(20)k:setFontName"FZY4JW--GB1-0.ttf"g.util.addLabelStrokeHex(k,"000000",1)k:setAnchorPoint(ccp(0,0))k:setPosition(ccp(2,-3))local l=k:getSize()local m=Layout:create()m:setSize(CCSize(l.width,20))m:addChild(k)local n={type=RichTextConst.TYPE_CUSTOM,node=m}table.insert(f,n)if g.util:isMeBySidAndPid(b.pid,b.server_id)then a.auraUpArm:setVisible(true)a.auraDownArm:setVisible(true)else a.auraUpArm:setVisible(false)a.auraDownArm:setVisible(false)end a.userInfoPnl:setVisible(true)a.emptyLab:setVisible(false)a.nameLab:setText(string.format("%s.s%d",b.uname,b.server_id%10000))a.levelLab:setText(string.format("LV.%d",b.level))a.FCLab:setText(string.format(lang"mineCs_31",g.util.dealNumToWanStr(b.fight_force)))local o if b.guild_id~=0 then a.guildLab:setText(string.format(lang"mineCs_32",b.guild))o=MineCsProxy:getGuildBonusData(b.guild_id,b.group_id)else a.guildLab:setText""end if o~=nil then a.guildBonusImg:setVisible(true)else a.guildBonusImg:setVisible(false)end a.headNote=string.format(NOTE_USERHEAD,b.pid)regNotification(a.headNote,a.onGetTrueHead,a)local p=g.userHeadManager:failedGet(b.utid,60,60,b.quality,b.dress_id)a:addUserHead(p)local q=g.timeManager:getServerTime()local r=b.begin_time+c.default_time*(b.extend_num+1)+c.final_protect_time local s=function()a:setData(b)end if r-q>0 then a.timer=g.timerManager:addTimer(r-q,nil,s,1,nil,nil)end end else a:setNoneProp()end a.panel:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)a.bgImg:setScale(.9*a.scale)g.util:shader(a.panel,1,true,true)elseif d==TOUCH_EVENT_ENDED then a.bgImg:setScale(a.scale)g.util:shader(a.panel,0,true,true)g.moduleManager.open(g.panelNameConst.mineCsPropPanel,b)elseif d==TOUCH_EVENT_CANCELED then a.bgImg:setScale(a.scale)g.util:shader(a.panel,0,true,true)end end)end
function setNoneProp(a)a:removeUserHead()a.userInfoPnl:setVisible(false)a.auraUpArm:setVisible(false)a.auraDownArm:setVisible(false)a.emptyLab:setText(lang"mineCs_33")a.emptyLab:setVisible(true)end
_B(_M,"onGetTrueHead",941,"addUserHead",6023,"removeUserHead",4987,"removeHeadNote",2575,"createInstance",239,"dispose",4075)
function addTX(a)g.assetManager:loadRes(string.format("%s%s",RES_CONST.ARM_PATH,RES_CONST.AURA_UP_ARM))a.auraUpArm=CCArmature:create(RES_CONST.AURA_UP_ARM)local b=a.auraUpArm:getAnimation()b:play(RES_CONST.AURA_UP_ARM)a.bgImg:addNode(a.auraUpArm)g.assetManager:loadRes(string.format("%s%s",RES_CONST.ARM_PATH,RES_CONST.AURA_DOWN_ARM))a.auraDownArm=CCArmature:create(RES_CONST.AURA_DOWN_ARM)local c=a.auraDownArm:getAnimation()c:play(RES_CONST.AURA_DOWN_ARM)a.backPnl:addNode(a.auraDownArm)a.auraUpArm:setScale(a.scale)a.auraDownArm:setScale(a.scale)end end)
_R("game/modules/mineCs/component/MineCsReportItem",function(...) module(...,_SU"BaseListViewCell",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
POS_CONST={x=20,y=90,w=715,h=54}
FILED_NAME={
lang("mineCs_34"),lang("mineCs_35")
}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_mineCs_reportItem")
a:addChild(a.panel)
a.timeLab=a.panel:getUIByName("Label_time")
a.bgImg=a.panel:getUIByName("Image_bg")
end
function setData(a,b,c)
super.setData(a,b,c)
a.timeLab:setText(os.date("%y-%m-%d %X",b.attack_time))
local d=g.databaseManager.mineCsPageReader:getRowById(b.page)
local e=MineCsProxy._propConfigData[d.mine_ids[b.position]]
local f=g.databaseManager.heroReader:getRowById(b.attack_utid).init_quality
local h=g.databaseManager.heroReader:getRowById(b.defend_utid).init_quality
local i
local j={}
local k=string.format(lang("translate_866"),
g.qualityColourConst.getColorStrByQid(f),string.format("%s.s%d",b.attack_uname,b.attack_serverid%10000),
g.qualityColourConst.getColorStrByQid(h),string.format("%s.s%d",b.defend_uname,b.defend_serverid%10000),
d.page_order)
local l=g.richTextUtil:hypertextToTable(k)
local m=ImageView:create()
m:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,e.mine_word_name))
m:setAnchorPoint(ccp(0,0))
local n=m:getSize()
local o=Layout:create()
o:addChild(m)
o:setSize(CCSize(24*3,24))
m:setPosition(ccp(0,-(n.height-24)/2))
i={
type=g.richTextConst.TYPE_CUSTOM,
node=o
}
table.insert(l,i)
local p={fontSize=24,color=ccc3(0xff,0xc8,0x5c)}
a.reportText=g.richTextUtil:createRichTextFromTable(l,CCSizeMake(POS_CONST.w,POS_CONST.h),p)
a.reportText:setAnchorPoint(ccp(0,1))
a.panel:addChild(a.reportText)
a.reportText:setPosition(ccp(POS_CONST.x,POS_CONST.y))
end
_B(_M,"clearData",3321,"dispose",3322) end)
_R("game/modules/mineCs/component/MineCsTechItem",function(...) module(...,_SU"BaseListViewCell",_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_mineCs_techItem")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.conditionLab=a.panel:getUIByName("Label_condition")
a.explainLab=a.panel:getUIByName("Label_explain")
a.costLab=a.panel:getUIByName("Label_cost")
a.stateImg=a.panel:getUIByName("Image_state")
a.openBtn=a.panel:getUIByName("Button_open")
a.techImg=a.panel:getUIByName("Image_tech")
a.openPanel=a.panel:getUIByName("Panel_open")
a.openBtn:enableTitleStroke(ccc3(0,0,0),1,true)
end
function setData(a,b,c)
a.nameLab:setText(b.name)
a.costLab:setText(b.cost[1][2])
a.techImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.icon))
local d=math.floor(MineCsProxy._tmpData.captureTime/3600)
if b.open==1 then
a.openPanel:setVisible(false)
a.conditionLab:setVisible(false)
a.stateImg:setVisible(true)
a.stateImg:loadTexture(string.format("%sicon/public_icon_yikaiqi.png",g.resPathConst.PublicSource))
elseif d>=b.hours_require then
a.openPanel:setVisible(true)
a.conditionLab:setVisible(true)
a.stateImg:setVisible(false)
a.conditionLab:setText(lang("mineCs_40"))
a.conditionLab:setColor(ccc3(0x52,0xf9,0x1e))
a.openBtn:setVisible(true)
a.openBtn:setTouchEnabled(true)
local e={
Button_open=function()
MineCsProxy:openTech(
b.id,
function()
a:setData(b,c)
end
)
end
}
a.panel:addEvent(e)
e={
Button_open=g.soundConst.SOUND_UI_NORMAL_CLICK
}
a.panel:addTouchBeginSoundMap(e)
else
a.openPanel:setVisible(false)
a.conditionLab:setVisible(true)
a.stateImg:setVisible(true)
a.stateImg:loadTexture(string.format("%sicon/public_icon_weikaiqi.png",g.resPathConst.PublicSource))
a.conditionLab:setText(string.format(lang("mineCs_41"),b.hours_require))
a.conditionLab:setColor(ccc3(0xca,0x95,0x43))
a.openBtn:setVisible(false)
a.openBtn:setTouchEnabled(false)
end
a.explainLab:setText(string.format(lang("mineCs_42"),b.bonus/100))
end end)
