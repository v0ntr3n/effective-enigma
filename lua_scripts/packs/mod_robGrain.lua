local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/robGrain/RobGrainCartDetailPanel",function()return function(...
)module(...,seeall("ui.BasePanel"),package.seeall)RobGrainProxy=require("game.modules.robGrain.RobGrainProxy")RobGrainData=g.
mainData.robGrainData LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")BaseHeroIcon=require(
"game.struct.heroIcon.BaseHeroIcon")HeroIconInfo=require("game.struct.heroIcon.HeroIconInfo")function ctor(self,options,data)
super.ctor(self,options)self.robGrainProxy=RobGrainProxy:ins()self.initData=type(data)=="table"and data or self.robGrainProxy.tmpCart if type(self.initData)~="table"then self:abortCtor()return end self:initPanel()end
function initPanel(self)self.panel=g.baseJsonUI:new("UI_robGrain_cart_detail_panel")self:addWidget(self.panel)self.heroUI={}
self:initComp()self:setDataToUI()self:setOutSideClose(true)end function initComp(self)self.armPnl=self.panel:getUIByName(
"Panel_arm")self.robLab=self.panel:getUIByName("Label_rob")self.robBtn=self.panel:getUIByName("Button_rob")self.defenderLab=
self.panel:getUIByName("Label_defender")self.defenderNameLab=self.panel:getUIByName("Label_defenderName")self.defenderLvLab=
self.panel:getUIByName("Label_defenderLv")self.defenderGuildLab=self.panel:getUIByName("Label_defenderClan")self.
defenderFcPnl=self.panel:getUIByName("Panel_defenderFighting")self.defenderFcLab=g.baseNumberImage:new(g.numberImageConst.
BATTLE_TYPE,-2)self.defenderFcPnl:addChild(self.defenderFcLab)self.ownerLab=self.panel:getUIByName("Label_owner")self.
ownerNameLab=self.panel:getUIByName("Label_ownerName")self.ownerLvLab=self.panel:getUIByName("Label_ownerLv")self.
ownerGuildLab=self.panel:getUIByName("Label_ownerClan")self.ownerFcPnl=self.panel:getUIByName("Panel_ownerFighting")self.
ownerFcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)self.ownerFcPnl:addChild(self.ownerFcLab)local callback=
function(...)self.robLab:setText(lang("ui_4638"))g.util:shader(self.robBtn,0,true)end self.robTimerLab=LessTimeLabelAdapter:
new()self.robTimerLab:regInfo(self.robLab,nil,nil,callback)g.util.addLabelStrokeHex(self.robLab,"82240f",1)for i=1,5 do local
tb={}tb.profile=self.panel:getUIByName("Image_hero"..i)tb.name=self.panel:getUIByName("Label_heroName"..i)table.insert(self.
heroUI,tb)end self.reward1=self.panel:getUIByName("Label_reward1")self.reward2=self.panel:getUIByName("Label_reward2")self.
panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())end function setDataToUI(self)
local data=self.initData if data.help_name==""then self.ownerLab:setVisible(false)self.defenderNameLab:setText(string.format(
"%s.S%d",data.name,data.server_id%10000))self.defenderNameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(data.
quality)))self.defenderLvLab:setText(data.level)if data.guild_name==""then self.defenderGuildLab:setText(lang("ui_2017"))else
self.defenderGuildLab:setText(data.guild_name)end self.defenderFcLab:setText(data.fight_force)else self.defenderNameLab:
setText(string.format("%s.S%d",data.help_name,data.server_id%10000))self.defenderNameLab:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(data.help_quality)))self.defenderLvLab:setText(data.help_level)if data.help_guild_name==""then self.
defenderGuildLab:setText(lang("ui_2017"))else self.defenderGuildLab:setText(data.help_guild_name)end self.defenderFcLab:
setText(data.help_fight_force)self.ownerNameLab:setText(string.format("%s.S%d",data.name,data.server_id%10000))self.
ownerNameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(data.quality)))self.ownerLvLab:setText(data.level)if
data.guild_name==""then self.ownerGuildLab:setText(lang("ui_2017"))else self.ownerGuildLab:setText(data.guild_name)end self.
ownerFcLab:setText(data.fight_force)end for i=1,5 do local ui=self.heroUI[i]local heroData=data.formationInfo[i]if heroData
then local record=g.databaseManager.heroReader:getRowById(heroData.htid)local heroIconInfo=HeroIconInfo:new()heroIconInfo:
init(heroData)local heroIcon=BaseHeroIcon:new()heroIcon:setHeroInfo(heroIconInfo,100)ui.profile:addChild(heroIcon)heroIcon:
refreshPlayerTitle()local evolveStr=heroData.evolve_level>1 and"+"..heroData.evolve_level or""ui.name:setText(record.name..
evolveStr)ui.name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.
priceTypeConst.HERO,heroData.htid))))else ui.profile:setVisible(false)end end local cartDbData=g.databaseManager.
robGrainCartReader:getRowById(data.car_tid)local lossRate=cartDbData.loss_grain local loss1,loss2=math.floor(cartDbData.
reward*lossRate[1]/10000),math.floor(cartDbData.reward*lossRate[2]/10000)if loss1==loss2 then self.reward1:setText(loss1)else
self.reward1:setText(string.format("%d~%d",loss1,loss2))end if data.gold_num>0 then local loss1,loss2=math.floor(data.
gold_num*lossRate[1]/10000),math.floor(data.gold_num*lossRate[2]/10000)if loss1==loss2 then self.reward2:setText(loss1)else
self.reward2:setText(string.format("%d~%d",loss1,loss2))end else self.reward2:setVisible(false)end local t_data=g.
databaseManager.heroReader:getInfoById(data.utid)local dress_id=tonumber(data.dress_id)local record=(dress_id and dress_id>0)
and g.databaseManager.fashionReader:getRowById(dress_id)or nil local motion_id=(record and record["model"]and record["model"]
[t_data.sex])or t_data.motion_id self:addArmature(motion_id,t_data)local cData=g.databaseManager.robGrainConfigReader:
getRowById(1)local restTime=cData.grainWar_cd+RobGrainData.last_rob_time-g.timeManager:getServerTime()if restTime<=0 then
self.robLab:setText(lang("ui_4638"))g.util:shader(self.robBtn,0,true)else self.robTimerLab:setLessTime(restTime)g.util:
shader(self.robBtn,1,true)end end function createTabEvent(self)local tab={}tab["Button_rob"]=function()self.robGrainProxy:
robGrain(self.initData)end return tab end function createTabSound(self)local tab={}tab["Button_rob"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return tab end function getName(self)return g.panelNameConst.robGrainCartDetailPanel end function
addArmature(self,motion_id,heroData)local data={type=g.modelConst.MT_NPC,motion_id=motion_id,npcData={},is_scale=heroData.
is_scale}self.armature=g.actionDisplayManager:getActionSprite(data)self.armPnl:addNode(self.armature,1)end function clear(
self)if self.robTimerLab then self.robTimerLab:dispose()self.robTimerLab=nil end if self.armature then self.armature:dispose(
)self.armature=nil end super.clear(self)end end end,true)_R("game/modules/robGrain/RobGrainConveySuccessPanel",function(...
)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RobGrainProxy=_RM
"robGrain.RobGrainProxy"RobGrainData=g.mainData.robGrainData DropRewardItem=_RU"DropRewardItem"_B(_M,"ctor",3271)function
initPanel(a)if not RobGrainData.arriveNotice then a:abortCtor()return end a.panel=g.baseJsonUI:new("UI_robGrain_conveyGrain_succeed_panel")a:addWidget(a.panel)a:initComp()a:
setOutSideClose(true)end function initComp(a)local b=a.panel:getUIByName("Label_clan_grainNum")local c=a.panel:getUIByName(
"Label_grainNum")local d=a.panel:getUIByName("ListView_reward")g.util.addLabelStrokeHex(a.panel:getUIByName("Label_title"),
"4f2000",1)a.panel:getUIByName("Button_close"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)d:setTouchEnabled(true)d:
setBounceEnabled(true)a.rewardLVA=ListViewWithBaseCellAdapter:new()a.rewardLVA:regUI(d,DropRewardItem,100,10)local e=
RobGrainData.arriveNotice b:setText(a.robGrainProxy.guild_grain)c:setText(e.grain_num)local f=g.util:parseDropsToTable(e.drop
)if e.gold~=0 then table.insert(f,{2,0,e.gold})end a.rewardLVA:resetData(f)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b["Button_continue"]=function()a:close()g.
moduleManager.open(g.panelNameConst.robGrainSelectCartPanel)end b["Button_close"]=function()a:close()end return b end
function createTabSound(a)local b={}b["Button_continue"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_close"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function getName(a)return g.panelNameConst.robGrainConveySuccessPanel end function clear(a
)if a.rewardLVA then a.rewardLVA:dispose()end RobGrainData.arriveNotice=nil super.clear(a)end end)_R(
"game/modules/robGrain/RobGrainFilterPanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RobGrainFilterItem=_RM"robGrain.component.RobGrainFilterItem"robGrainData=g.mainData.
robGrainData UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",2791)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_robGrain_choose")a:addWidget(a.panel)g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x4f,0x20,0x00))a.
panel:getUIByName("Button_select"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a:initComp()a:regNote()a:setDataToUI()a:
setOutSideClose(true)end function initComp(a)local b=a.panel:getUIByName("ListView_show")b:setTouchEnabled(true)a.showLVA=
ListViewWithBaseCellAdapter:new()a.showLVA:regUI(b,RobGrainFilterItem,50,6,1,334,0)a.panel:addEvent(a:createTabEvent())a.
panel:addTouchBeginSoundMap(a:createTabSound())end function setDataToUI(a)local b={}local c=robGrainData.filterData local d={
1,2,3}for e,f in ipairs(d)do local h={}h.bSelect=c[f]h.sData=g.databaseManager.robGrainCartReader:getRowById(f)b[e]=h end a.
showLVA:resetData(b)a.typeData=b end _B(_M,"regNote",2,"removeNote",2)function createTabEvent(a)local b={}b["Button_select"]=
function()local b={}for c,d in ipairs(a.typeData)do if d.bSelect then b[c]=true else b[c]=false end end robGrainData.
filterData=b a.parent:filterCart()a:close()end return b end _B(_M,"createTabSound",1968)function getName(a)return g.
panelNameConst.robGrainFilterPanel end function clear(a)if a.showLVA then a.showLVA:dispose()end a:removeNote()super.clear(a)
end end)_R("game/modules/robGrain/RobGrainInvitePanel",function(...)module(...,_SU"BasePanel",_PS)RobGrainProxy=_RM
"robGrain.RobGrainProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RobGrainInviteItem=_RM
"robGrain.component.RobGrainInviteItem"function ctor(a,b,c)super.ctor(a,b)a.robGrainProxy=RobGrainProxy:ins()a.robGrainProxy:
getInviteList(function(...)a:initPanel()end)end function initPanel(a)a.panel=g.baseJsonUI:new("UI_robGrain_invite_panel")a:
addWidget(a.panel)a:initComp()a:setOutSideClose(true)end function initComp(a)g.util.addLabelStrokeHex(a.panel:getUIByName(
"Label_title"),"000000",1)local b=a.panel:getUIByName("ListView_main")b:setDirection(1)b:setTouchEnabled(true)b:
setBounceEnabled(true)a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(b,RobGrainInviteItem,134,10,1,664,0)a.
mainLVA:resetData(a.robGrainProxy.inviteList)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())end _B(_M,"createTabEvent",533,"createTabSound",533)function getName(a)return g.panelNameConst.
robGrainInvitePanel end _B(_M,"clear",2251)end)_R("game/modules/robGrain/RobGrainMyCartDetailPanel",function(...)module(...,
_SU"BasePanel",_PS)LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"RobGrainProxy=_RM"robGrain.RobGrainProxy"RobGrainData=g.
mainData.robGrainData _B(_M,"ctor",3271)function initPanel(a)if not RobGrainData:getMyCart()then a:abortCtor()return end a.panel=g.baseJsonUI:new("UI_robGrain_myCart_detail_panel")a:
addWidget(a.panel)a:initComp()a:setOutSideClose(true)end function initComp(a)local b=a.panel:getUIByName("Label_time")local c
=a.panel:getUIByName("Label_grainNum")local d=a.panel:getUIByName("Label_itemNum")local e=a.panel:getUIByName("Label_goldNum"
)local f=a.panel:getUIByName("Label_robbedNum")local h=a.panel:getUIByName("Label_protectorName")a.timerLab=
LessTimeLabelAdapter:new()a.timerLab:regInfo(b)local i=RobGrainData:getMyCart()local j=i.end_time-g.timeManager:
getServerTime()a.timerLab:setLessTime(j)local k,l=RobGrainData:calculateRes(i)local m=g.databaseManager.robGrainCartReader:
getRowById(i.car_tid)c:setText(k)d:setText(m.drop_reward[1][3])if l>0 then e:setText(l)else e:setVisible(false)end f:setText(
i.be_attack_num)if i.help_name~=""then h:setText(i.help_name)else h:setText(lang("ui_2017"))end a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.robGrainMyCartDetailPanel end function clear(a)if a.timerLab then a.timerLab:
dispose()a.timerLab=nil end super.clear(a)end end)_R("game/modules/robGrain/RobGrainOfferListPanel",function(...)module(...,
_SU"BasePanel",_PS)TabButtonList=_RU"TabButtonList"RobGrainProxy=_RM"robGrain.RobGrainProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RobGrainOfferListItem=_RM"robGrain.component.RobGrainOfferListItem"function ctor(a,b,c)super.
ctor(a,b)a.listType=nil a.robGrainProxy=RobGrainProxy:ins()a.robGrainProxy:getOfferList(function(...)a:initPanel()end,1)end
function initPanel(a)a.panel=g.baseJsonUI:new("UI_robGrain_offer_panel")a:addWidget(a.panel)g.util.addLabelStrokeHex(a.panel:
getUIByName("Label_title"),"4f2000",1)a:initComp()a:setOutSideClose(true)end function initComp(a)a.tabBtns={}local b={}for c=
1,2 do local d=a.panel:getUIByName("Button_offer_group"..c)b[d]=function()a:tabButtonHandler(c)end a.tabBtns[c]=d end a.
tabButtonList=TabButtonList:new()a.tabButtonList:setButtons(b)a.tabButtonList:setAllDefaultSound(g.soundConst.
SOUND_UI_NORMAL_TABBUTTON)local e=a.panel:getUIByName("ListView_main")e:setDirection(1)e:setTouchEnabled(true)e:
setBounceEnabled(true)a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(e,RobGrainOfferListItem,124,10,1,866,0)local
f=function(b,c)if c==SCROLLVIEW_EVENT_BOUNCE_BOTTOM then a:updateLVData()end end a.mainLVA:regScorllViewEventCb(f)a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.tabButtonList:setDefaultSelect(a.tabBtns[1])a:
tabButtonHandler(1)end function tabButtonHandler(a,b)local c=a.robGrainProxy.offerList if c[b]then a.listType=b a.mainLVA:
resetData(a.robGrainProxy.offerList[b])else local d=function(...)a.listType=b a.mainLVA:resetData(a.robGrainProxy.offerList[b
])end a.robGrainProxy:getOfferList(d,b,1)end end function updateLVData(a)local b=a.robGrainProxy if a.listType==2 then if not
b.offerCacheFull then local c=function(...)a.mainLVA:resetData(b.offerList[2])end b:getOfferList(function(...)c()end,a.
listType,b.offerCachePage+1)end end end function createTabEvent(a)local b={}b["Button_send_offer"]=function()g.moduleManager.
open(g.panelNameConst.robGrainSendOfferPanel)end return b end function createTabSound(a)local b={}b["Button_send_offer"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end function getName(a)return g.panelNameConst.robGrainOfferListPanel end function
clear(a)if a.mainLVA then a.mainLVA:dispose()end a.robGrainProxy:resetOfferList()super.clear(a)end end)_R(
"game/modules/robGrain/RobGrainProxy",function(...)module(...,_SC"BaseProxy",_PS)FightProxy=require
"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"RobGrainData=g.mainData.robGrainData _B(_M,"ins",
951)function ctor(a)a.ignoreRefreshCost=false a:resetOfferList()super.ctor(a)end function resetOfferList(a)a.offerList={}a.
offerCachePage=0 a.offerCacheFull=false end function essentialData(a)return{g.mainData.userdata,g.mainData.bagData,g.mainData
.heroFormationData}end _B(_M,"_isModuleRequestRepeat",8)function _moduleRequestMethodName(a)return g.netConst.
CS_ROBGRAIN_GET_MAP_DATA end function parseData(a,b)a.guild_grain=b.guild_grain a.cars=b.cars end function getMyInfo(a,b)g.
network:sendMsg(g.netConst.CS_ROBGRAIN_GET_MY_INFO,function(c,d)a:onGetMyInfo(c,b)end,{})end function onGetMyInfo(a,b,c)
RobGrainData:parseData(b)if c then c()end end function getCartData(a,b,c)g.network:sendMsg(g.netConst.CS_ROBGRAIN_GET_CARINFO
,function(b,d)a:onGetCartData(b,c)end,{b})end function onGetCartData(a,b,c)a.tmpCart=b if c then c()end end function
refreshMap(a,b)local c=g.databaseManager.robGrainConfigReader:getRowById(1)if g.timeManager:getServerTime()-RobGrainData.
last_refresh_time<=c.refresh_cd then g.alertSuspend:showAlert(lang"translate_1267")else g.network:sendMsg(g.netConst.
CS_ROBGRAIN_REFRESH_MAP,function(c,d)a:onRefreshMap(c,b)end,{})end end function onRefreshMap(a,b,c)a.cars=b RobGrainData.
last_refresh_time=g.timeManager:getServerTime()if c then c()end end function getInviteList(a,b)g.network:sendMsg(g.netConst.
CS_ROBGRAIN_GET_INVITE_LIST,function(c,d)a:onGetInviteList(c,b)end,{})end function onGetInviteList(a,b,c)if type(b)~="table"
then return end local d=function(a,b)return(tonumber(a and a.fight_force)or 0)>(tonumber(b and b.fight_force)or 0)end table.
sort(b,d)a.inviteList=b if c then c()end end function robGrain(a,b,c)local d=g.timeManager:getServerTime()local e=g.
databaseManager.robGrainConfigReader:getRowById(1)local f=g.databaseManager.robGrainCartReader:getRowById(b.car_tid)if b.
gold_num>0 then local h=(b.end_time-f.time)+e.gold_grain_protect_time-d if h>0 then g.alertSuspend:showAlert(string.format(
lang"translate_1268",h))return end end if RobGrainData.rob_num>=e.grain_loot_num then g.alertSuspend:showAlert(lang
"translate_1269")elseif b.be_attack_num>=e.grainCar_loot_num then g.alertSuspend:showAlert(lang"translate_1270")g.
moduleManager.close(g.panelNameConst.robGrainCartDetailPanel)sendNotification(g.noteConst.ROB_GRAIN_DELETE_CART,a:
getIndexById(b.car_id))elseif d-RobGrainData.last_rob_time<=e.grainWar_cd then g.alertSuspend:showAlert(lang"translate_1271")
else g.network:sendMsg(g.netConst.CS_ROBGRAIN_ROB_GRAIN,function(d,e)a:onRobGrain(d,b,c)end,{b.car_id})end end function
onRobGrain(a,b,c,d)if b.ret=='ok'then RobGrainData.last_rob_time=g.timeManager:getServerTime()local e=g.mainData.userdata
local f={}f.myInfo={name=e.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData
:getFc(),htid=e.utid}if c.help_name~=""then f.oppoInfo={name=c.help_name,quality=c.help_quality,fc=c.help_fight_force,htid=c.
help_utid}else f.oppoInfo={name=c.name,quality=c.quality,fc=c.fight_force,htid=c.utid}end g.moduleManager.close(g.
panelNameConst.robGrainCartDetailPanel)FightProxy:decodeFightReport(b.battleRecord)FightProxy:setFightBaseData{isJump=true}a.
tBattleCB=function()a:battleCB(b,c,f)end RobGrainData.isInScene=false g.battleManager:creatFight(g.fightConst.ROB_GRAIN_FIGHT
,f)else if b.ret=='out_of_num'then g.alertSuspend:showAlert(lang"translate_1270")sendNotification(g.noteConst.
ROB_GRAIN_DELETE_CART,a:getIndexById(c.car_id))else g.alertSuspend:showAlert(lang"translate_1272")end g.moduleManager.close(g
.panelNameConst.robGrainCartDetailPanel)end if d then d()end end function battleCB(a,b,c,d)local e=b.result local f=
CopyAccountDto:new()local h=g.mainData.userdata local i=g.databaseManager.robGrainCartReader:getRowById(c.car_tid)local j=g.
mainData.userdata.uname local k=g.mainData.heroFormationData:getFc()f.myInfo={name=j,fc=k}f.friendInfo=d.oppoInfo f.
fightReportId=b.brid f.fightReport=b.battleRecord f.type=CopyAccountDto.TYPE_ROB_GRAIN f.htid=g.mainData.userdata.utid f.
backCb=function(...)g.moduleManager.backScene()sendNotification(g.noteConst.ROB_GRAIN_OPEN_SUCCESS_PANEL)end if e then local
l=math.floor(c.gold_num*b.loss_rate/10000)local m=math.floor(i.reward*b.loss_rate/10000)local n={}table.insert(n,{38,0,m})if
l>0 then table.insert(n,{2,0,l})end f.resource=n h.gold=h.gold+l h.grain=h.grain+m RobGrainData.rob_num=RobGrainData.rob_num+
1 sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_ROBGRAIN})sendNotification(g.
noteConst.ROB_GRAIN_REFRESH_REDP)g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=f})sendNotification(g.noteConst.
ROB_GRAIN_BASE_INFO_CHG)elseif not e then g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})end RobGrainData.
isInScene=true end function refreshCart(a,b,c,d)if RobGrainData.car_tid>=5 then g.alertSuspend:showAlert(lang"translate_1261"
)return end if b==3 and g.mainData.userdata.gold<c then g.alertSuspend:showAlert(lang"world_team_23")return end g.network:
sendMsg(g.netConst.CS_ROBGRAIN_REFRESH_CAR,function(e,f)a:onRefreshCart(e,b,c,d)end,{})end function onRefreshCart(a,b,c,d,e)
if c==3 then g.mainData.userdata:delGoldRecharge(d)end if RobGrainData.car_tid==b.car_tid then g.alertSuspend:showAlert(lang
"translate_1273")else local f=g.databaseManager.robGrainCartReader:getRowById(b.car_tid)g.alertSuspend:showAlert(string.
format(lang"translate_1274",f.name))AudioEngine.playEffectByID(428)end RobGrainData.refresh_car_num=RobGrainData.
refresh_car_num+1 RobGrainData.car_tid=b.car_tid if e then e()end end function _seqRefreshToTopCart(a,b)if RobGrainData.
car_tid>=4 then if b then b()end return end local c=g.databaseManager.robGrainConfigReader:getRowById(1)local d=g.
databaseManager.robGrainCartReader:getRowById(RobGrainData.car_tid)local e=1 local f=0 if c.free_refresh_num-RobGrainData.
refresh_car_num<=0 then local h=g.mainData.bagData:getNumByTempId(d.cost_item[1][2])local i=d.cost_item[1][3]if h<i then e=3
f=d.cost_copper[1][3]if g.mainData.userdata.gold<f then g.alertSuspend:showAlert(lang"world_team_23")if b then b()end return
end else e=2 end end g.network:sendMsg(g.netConst.CS_ROBGRAIN_REFRESH_CAR,function(c)if type(c)~="table"or not c.car_tid then
if b then b()end return end if e==3 then g.mainData.userdata:delGoldRecharge(f)end RobGrainData.refresh_car_num=RobGrainData.
refresh_car_num+1 RobGrainData.car_tid=c.car_tid if RobGrainData.car_tid>=4 then local d=g.databaseManager.robGrainCartReader
:getRowById(c.car_tid)g.alertSuspend:showAlert(string.format(lang"translate_1274",d.name))AudioEngine.playEffectByID(428)if b
then b()end else g.timerManager:addTimer(.06,nil,function()a:_seqRefreshToTopCart(b)end,1)end end,{},true)end function
callCart(a,b,c,d)if b==2 and g.mainData.userdata.gold<c then g.alertSuspend:showAlert(lang"world_team_23")return end if
RobGrainData.car_tid>=4 then g.alertSuspend:showAlert(lang"translate_386")return end local e=g.databaseManager.
robGrainConfigReader:getRowById(1)if b==2 and g.mainData.userdata.vip<(e.goldCall_vip or 4)then a:_seqRefreshToTopCart(d)
return end g.network:sendMsg(g.netConst.CS_ROBGRAIN_CALL_CAR,function(e,f)a:onCallCart(e,b,c,d)end,{})end function
onCallCart(a,b,c,d,e)if b=="err"or b=="fail"or b==false then if c==2 then a:_seqRefreshToTopCart(e)elseif e then e()end
return end if c==2 then g.mainData.userdata:delGoldRecharge(d)end RobGrainData.car_tid=4 if e then e()end end function
startConvey(a,b)local c if a.invite then c=a.invite.uid end if a:checkStartConvey()then g.network:sendMsg(g.netConst.
CS_ROBGRAIN_DEPART,function(c,d)a:onStartConvey(c,b)end,{c})end end function checkStartConvey(a)local b=g.databaseManager.
robGrainConfigReader:getRowById(1)if RobGrainData.trans_num-b.grain_transport_num>=0 then g.alertSuspend:showAlert(lang
"translate_1275")return false else local c=g.timeManager:getServerTime()local d=c-g.timeUtil:getToday0AmTimeStamp(c)local e=
false for f,h in ipairs(b.exist_time)do if d>=g.timeUtil:getSecondByStr(h[1])and d<g.timeUtil:getSecondByStr(h[2])then e=true
break end end if e then return true else g.alertSuspend:showAlert(b.cart_des)return false end end end function onStartConvey(
a,b,c)local d=true if b.ret=="ok"then RobGrainData.myCart=b.myCart RobGrainData.myCart.isMine=true RobGrainData.trans_num=
RobGrainData.trans_num+1 RobGrainData.car_tid=1 d=true sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.
menuConst.MAIN_TIPS_MENU_ROBGRAIN})sendNotification(g.noteConst.ROB_GRAIN_REFRESH_REDP)elseif b.ret=="out_of_num"then g.
alertSuspend:showAlert(lang"translate_1276")d=false end a.invite=nil if c then c(d)end sendNotification(g.noteConst.
ROB_GRAIN_BASE_INFO_CHG)sendNotification(g.noteConst.ROB_GRAIN_REFRESH_MY_CART)sendNotification(g.noteConst.
ROB_GRAIN_START_CONVEY)end function getCanOfferList(a,b)g.network:sendMsg(g.netConst.CS_ROBGRAIN_GET_CAN_OFFERLIST_INFO,
function(c,d)a:onGetCanOfferList(c,b)end,{})end function onGetCanOfferList(a,b,c)a.canOfferList=b if c then c()end end
function canOfferListSearch(a,b,c,d)g.network:sendMsg(g.netConst.CS_ROBGRAIN_CAN_OFFERLIST_SEARCH,function(b,c)a:
onCanOfferListSearch(b,d)end,{b,c})end function onCanOfferListSearch(a,b,c)if b=="sensitive_word"then g.alertSuspend:
showAlert(lang"translate_2427")return end a.canOfferList=b if#b==0 then g.alertSuspend:showAlert(lang"translate_1530")end if
c then c()end end function getOfferList(a,b,c,d)g.network:sendMsg(g.netConst.CS_ROBGRAIN_GET_OFFERLIST,function(e,f)a:
onGetOfferList(e,b,c,d)end,{c,d})end function onGetOfferList(a,b,c,d,e)if _G.type(b)~="table"then return end if d==1 then a.
offerList[1]=b else if e==1 then a.offerList[2]=b else for f,g in ipairs(b)do table.insert(a.offerList[2],g)end end a.
offerCachePage=e if#b<50 then a.offerCacheFull=true end end if c then c()end end function offer(a,b,c,d)local e=g.
databaseManager.robGrainConfigReader:getRowById(1)local f=true for h,i in ipairs(e.offer_consume)do if not g.spendManager:
checkItemIsEnoughByInfo(i[2],i[3],true)then f=false break end end if f then g.network:sendMsg(g.netConst.CS_ROBGRAIN_OFFER,
function(e,f)a:onOffer(e,b,c,d)end,{b.car_id})end end function onOffer(a,b,c,d,e)if b=='ok'then g.alertSuspend:showAlert(lang
"translate_1531")g.moduleManager.close(g.panelNameConst.robGrainSendOfferPanel)elseif b=='have'then g.alertSuspend:showAlert(
lang"translate_1532")else g.alertSuspend:showAlert(lang"translate_1533")end table.remove(a.offerList,d)if e then e()end
sendNotification(g.noteConst.ROB_GRAIN_REFRESH_SEND_OFFER_LIST)end function setInvitePlayer(a,b,c)a.invite=b if c then c()end
sendNotification(g.noteConst.ROB_GRAIN_INVITE_PLAYER_CHG)g.moduleManager.close(g.panelNameConst.robGrainInvitePanel)end
function getIndexById(a,b)for c,d in ipairs(a.cars)do if d.car_id==b then return c end end end function enterRobGrain(a)if
RobGrainData:checkIsOpen(true)then local b=function()if RobGrainData.team_id==0 then g.alertSuspend:showAlert(lang
"translate_1760")else g.moduleManager.open(g.sceneNameConst.robGrainScene,nil,true)end end if not RobGrainData.isReady then a
:getMyInfo(b)else b()end end end end)_R("game/modules/robGrain/RobGrainRankRewardPanel",function(...)module(...,_SU
"BasePanel",_PS)RobGrainProxy=_RM"robGrain.RobGrainProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RobGrainRankRewardItem=_RM"robGrain.component.RobGrainRankRewardItem"_B(_M,"ctor",2049)function initPanel(a)a.panel=g.
baseJsonUI:new("UI_robGrain_rewardPreview_panel")a:addWidget(a.panel)g.util.addLabelStrokeHex(a.panel:getUIByName(
"Label_title"),"4f2000",1)a:initComp()a:setOutSideClose(true)end function initComp(a)local b=a.panel:getUIByName(
"ListView_main")b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,RobGrainRankRewardItem,168,10,1,735,0)local c={}local d=#(g.databaseManager.robGrainRankRewardReader:
getAllIds())for e=1,d do c[e]=g.databaseManager.robGrainRankRewardReader:getRowById(e)end a.rewardLVA:resetData(c)a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createTabEvent",533,"createTabSound",
533)function getName(a)return g.panelNameConst.robGrainRankRewardPanel end _B(_M,"clear",2254)end)_R(
"game/modules/robGrain/RobGrainRefreshHintPanel",function()return function(...)module(...,seeall("ui.BasePanel"),package.
seeall)ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")RobGrainProxy=require(
"game.modules.robGrain.RobGrainProxy")function ctor(self,options,data)super.ctor(self,options) if not data then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self.initData=data self.
robGrainProxy=RobGrainProxy:ins()self:initPanel()end function initPanel(self)self.panel=g.baseJsonUI:new("UI_robGrain_hint")
self:addWidget(self.panel)self.hint1Lab=self.panel:getUIByName("Label_hint1")self.hint2Lab=self.panel:getUIByName(
"Label_hint2")self.checkBtn=self.panel:getUIByName("Button_check")self.checkImg=self.panel:getUIByName("Image_check")self.
panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)self.panel:getUIByName("Button_confirm"):
enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)self.checkImg:setVisible(self.robGrainProxy.ignoreRefreshCost)self:initComp()
self:setOutSideClose(true)end function initComp(self)self.hint1Lab:setText(self.initData.tip1)self.hint2Lab:setText(self.
initData.tip2)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())end function
checkHandler(self)self.robGrainProxy.ignoreRefreshCost=not self.robGrainProxy.ignoreRefreshCost self.checkImg:setVisible(self
.robGrainProxy.ignoreRefreshCost)end function createTabEvent(self)local tab={}tab["Button_check"]=function()self:
checkHandler()end tab["Button_cancel"]=function()self:close()end tab["Button_confirm"]=function()local cb=self.initData and
self.initData.cb self:close()if type(cb)=="function"then cb()end end return tab end function createTabSound(self)local tab={}
tab["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function getName(self)return g.panelNameConst.
robGrainRefreshHintPanel end function clear(self)super.clear(self)end end end,true)_R("game/modules/robGrain/RobGrainScene",
function(...)module(...,_SU"BaseScene",_PS)LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"RobGrainCart=_RM
"robGrain.component.RobGrainCart"RobGrainProxy=_RM"robGrain.RobGrainProxy"RobGrainData=g.mainData.robGrainData Counter=_RS
"counter.Counter"UIEffectUtil=require"ui.UIEffectUtil"FrameRate=60 ARM_PATH="common/"function ctor(a,b)super.ctor(a,options)a
.robGrainProxy=RobGrainProxy:ins()a.carts={}a.cartsTimer={}a.extendInfo=true a.robGrainProxy:checkDataAvialable(function(...)
a:initUI()end)end function initUI(a)a:loadRes()a.panel=g.baseJsonUI:new"UI_robGrain_main"a:addWidget(a.panel)a:initComp()a:
setDataToUI()AudioEngine.playEffectByID(115)end function initComp(a)local b=g.databaseManager.robGrainConfigReader:
getRowById(1)a.refreshCDLab=a.panel:getUIByName"Label_refresh_cd"a.clanGrainNum=a.panel:getUIByName"Label_clanGrainNum"a.
grainNum=a.panel:getUIByName"Label_grainNum"a.restConveyNum=a.panel:getUIByName"Label_conveyGrainNum"a.restRobNum=a.panel:
getUIByName"Label_robNum"a.arrowBtn=a.panel:getUIByName"Button_arrow"a.infoImg=a.panel:getUIByName"Image_info"a.mapView=a.
panel:getUIByName"ScrollView_map"a.goldNumLab=a.panel:getUIByName"Label_goldNum"a.startConveyLab=a.panel:getUIByName
"Label_startConvey"a.timeDesLab=a.panel:getUIByName"Label_timeDes"a.offerItemNum=a.panel:getUIByName"Label_offerItemNum"g.
util.addLabelStrokeHex(a.panel:getUIByName"Label_clanGrainDes","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName
"Label_grainDes","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName"Label_grainNum_des","000000",1)g.util.
addLabelStrokeHex(a.panel:getUIByName"Label_robNum_des","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName
"Label_goldNum_des","000000",1)g.util.addLabelStrokeHex(a.startConveyLab,"000000",1)g.util.addLabelStrokeHex(a.panel:
getUIByName"Label_des1","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName"Label_timeDes","000000",1)g.util.
addLabelStrokeHex(a.panel:getUIByName"Label_des1_1","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName
"Label_offerItem_des","000000",1)g.util.addLabelStrokeHex(a.panel:getUIByName"Label_filterDes","000000",1)a.timeDesLab:
setText(b.time_show)a.mapView:setInnerContainerSize(CCSize(2272,768))a:initRollBg()local c=Layout:create()c:setSize(CCSize(
2272,768))a.scrollviewBg=c a.mapView:addChild(c,0,1)if g.layerManager.is_need_selfAdaptation_bg then local d=g.config.
designSize.width*g.layerManager.selfAdaptation_scaleX local e=(g.config.designSize.width-d)/2 a.mapView:setPositionX(e)a.
mapView:setSize(CCSize(d,a.mapView:getSize().height))end local f=function(...)a.refreshCDLab:setVisible(false)end a.
refreshTimerLab=LessTimeLabelAdapter:new()a.refreshTimerLab:regInfo(a.refreshCDLab,nil,nil,f)local h=function(...)a.
startConveyLab:setText(lang"ui_2229")end a.startConveyTimerLab=LessTimeLabelAdapter:new()a.startConveyTimerLab:regInfo(a.
startConveyLab,nil,nil,h)a:initExtendComp()g.util.addLabelStrokeHex(a.refreshCDLab,"82240f",1)end function initRollBg(a)a.
sceneBg=g.baseJsonUI:new"UI_robGrain_main_bg"a.mapView:addChild(a.sceneBg)local b=CCArray:create()local c=function()a.sceneBg
:setPosition(ccp(0,0))end b:addObject(CCMoveBy:create(10,ccp(-1136,0)))b:addObject(CCCallFunc:create(c))a.sceneBg:runAction(
CCRepeatForever:create(CCSequence:create(b)))end _B(_M,"initExtendComp",6102)function setDataToUI(a)a:onGoldChange()a:
onBaseInfoChg()a.clanGrainNum:setText(g.util.dealNumToWanStr(a.robGrainProxy.guild_grain))a:refreshMap()local b=RobGrainData:
getMyCart()if b then local c,d=a.myCart:getPosition()local e=(c-568)/1136*100 if e<0 then e=0 elseif e>100 then e=100 end a.
mapView:jumpToPercentHorizontal(e)end a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:
onItemNumChg()a:regNote()a:sceneReady()RobGrainData.isInScene=true a:openSuccessPanel()end function onItemNumChg(a)a.
offerItemNum:setText(g.mainData.bagData:getNumByTempId(15105))end function onGoldChange(a)a.goldNumLab:setText(g.mainData.
userdata:getGoldRecharge())end function openSuccessPanel(a)if RobGrainData.arriveNotice then g.moduleManager.open(g.
panelNameConst.robGrainConveySuccessPanel)end end function refreshMap(a)local b=g.databaseManager.robGrainConfigReader:
getRowById(1)local c=b.refresh_cd-(g.timeManager:getServerTime()-RobGrainData.last_refresh_time)if c<0 then a.refreshCDLab:
setVisible(false)a.refreshTimerLab:setLessTime(0)else a.refreshCDLab:setVisible(true)a.refreshTimerLab:setLessTime(c)end
local d=g.databaseManager.robGrainConfigReader:getRowById(1)a:initOtherCarts()a:initMyCart()end function onBaseInfoChg(a)
local b=g.databaseManager.robGrainConfigReader:getRowById(1)a.grainNum:setText(g.util.dealNumToWanStr(g.mainData.userdata.
grain))a.restConveyNum:setText(b.grain_transport_num-RobGrainData.trans_num)a.restRobNum:setText(b.grain_loot_num-
RobGrainData.rob_num)end function onDeleteCart(a,b)a:removeCart(b.data)end function initMyCart(a)a:removeCart(0)local b=g.
timeManager:getServerTime()local c=RobGrainData:getMyCart()if c then local d=c.end_time-b a.startConveyTimerLab:setLessTime(d
)local e=RobGrainCart:new()e:setData(c)e:setFather(a)local f=g.databaseManager.robGrainCartReader:getRowById(c.car_tid)a.
scrollviewBg:addChild(e,341)local h=c.end_time-b local i=2000*h/f.time e:setPosition(ccp(136+2000-i,123))a.myCart=e local j=
CCArray:create()local k=function()a:removeCart(0)end j:addObject(CCMoveBy:create(h,ccp(i,0)))j:addObject(CCCallFunc:create(k)
)a.myCart:runAction(CCSequence:create(j))else a.startConveyTimerLab:setLessTime(0)a.startConveyLab:setText(lang"ui_2229")end
end function onStartConvey(a)a.mapView:jumpToPercentHorizontal(0)end function initOtherCarts(a)for b,c in pairs(a.carts)do a:
removeCart(b)end a.carts={}local d=a.robGrainProxy.cars local e=g.timeManager:getServerTime()for f,h in ipairs(d)do local i=
RobGrainCart:new()i:setData(h)i:setFather(a)local j=g.databaseManager.robGrainCartReader:getRowById(h.car_tid)local k=h.
end_time-e local l=2272*k/j.time local m=111+(3-(f-1))%4*84+math.random(84)i:setPosition(ccp(2272-l,m))a.scrollviewBg:
addChild(i,464-m)a.carts[f]=i local n=CCArray:create()local o=function()a:removeCart(f)end n:addObject(CCMoveBy:create(k,ccp(
l,0)))n:addObject(CCCallFunc:create(o))i:runAction(CCSequence:create(n))end a:filterCart()end function removeCart(a,b)if b==0
then if a.myCart then a.myCart:removeFromParentAndCleanup(true)a.myCart=nil end else if a.carts[b]then a.carts[b]:
removeFromParentAndCleanup(true)a.carts[b]=nil end end end function filterCart(a)for b,c in ipairs(a.carts)do c:setFilter()
end end function createTabEvent(a)local b={}b.Button_back=function()g.mainData.configData:setConfig("robGrainFilter",
RobGrainData.filterData)g.moduleManager.backScene()end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.
introductionPanel,33)end b.Button_formation=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b.
Button_price_list=function()g.moduleManager.open(g.panelNameConst.robGrainOfferListPanel)end b.Button_refresh=function()a.
robGrainProxy:refreshMap(function(...)a:refreshMap()end)end b.Button_startConvey=function()local b=RobGrainData:getMyCart()if
b then g.moduleManager.open(g.panelNameConst.robGrainMyCartDetailPanel)else if a.robGrainProxy:checkStartConvey()then g.
moduleManager.open(g.panelNameConst.robGrainSelectCartPanel)end end end b.Button_ranking=function()g.moduleManager.open(g.
panelNameConst.ranklistPanel,{g.ranklistConst.ROB_GRAIN,g.ranklistConst.ROB_GRAIN_GUILD_GRAIN})end b.Button_reward_preview=
function()g.moduleManager.open(g.panelNameConst.robGrainRankRewardPanel)end b.Button_offer=function()g.moduleManager.open(g.
panelNameConst.robGrainOfferListPanel)end b.Button_arrow=function()a:extendInfoHandler()end b.Button_filtrate=function()g.
moduleManager.open(g.panelNameConst.robGrainFilterPanel,a)end return b end _B(_M,"extendInfoHandler",7136)function
createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_explain=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_price_list=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_refresh=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_startConvey=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_ranking=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reward_preview=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_offer=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_arrow=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_filtrate=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function getName(a)return g.sceneNameConst.robGrainScene end
function upToTop(a)a:openSuccessPanel()end function clear(a)AudioEngine.stopEffectByID(115)RobGrainData.isInScene=false a.
myCart=nil a.carts={}if a.refreshTimerLab then a.refreshTimerLab:dispose()a.refreshTimerLab=nil end if a.startConveyTimerLab
then a.startConveyTimerLab:dispose()a.startConveyTimerLab=nil end a:removeRes()a:removeNote()super.clear(a)end function
regNote(a)regNotification(g.noteConst.ROB_GRAIN_REFRESH_MY_CART,a.initMyCart,a)regNotification(g.noteConst.
ROB_GRAIN_START_CONVEY,a.onStartConvey,a)regNotification(g.noteConst.ROB_GRAIN_BASE_INFO_CHG,a.onBaseInfoChg,a
)regNotification(g.noteConst.ROB_GRAIN_DELETE_CART,a.onDeleteCart,a)regNotification(g.noteConst.ROB_GRAIN_OPEN_SUCCESS_PANEL,
a.openSuccessPanel,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onItemNumChg,a)g.mainData.userdata:bindSetter("gold",a.
onGoldChange,a)end function removeNote(a)removeNotification(g.noteConst.ROB_GRAIN_REFRESH_MY_CART,a)removeNotification(g.
noteConst.ROB_GRAIN_START_CONVEY,a)removeNotification(g.noteConst.ROB_GRAIN_BASE_INFO_CHG,a)removeNotification(g.noteConst.
ROB_GRAIN_DELETE_CART,a)removeNotification(g.noteConst.ROB_GRAIN_OPEN_SUCCESS_PANEL,a)removeNotification(g.noteConst.
BAG_DATA_CHANGE,a)g.mainData.userdata:unbindSetter("gold",a)end function loadRes(a)g.assetManager:loadRes(string.format(
"%s%s",ARM_PATH,"qiangliangTX_yuanbao"))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,"qiangliangTX_xuanzekuang"))g.
assetManager:loadRes(string.format("%s%s",ARM_PATH,"qiangliangTX_jiaoditishi"))end function removeRes(a)g.assetManager:
removeRes(string.format("%s%s",ARM_PATH,"qiangliangTX_yuanbao"))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,
"qiangliangTX_xuanzekuang"))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,"qiangliangTX_jiaoditishi"))end _B(_M,
"hideScene",1209,"backScene",1202)end)_R("game/modules/robGrain/RobGrainSelectCartPanel",function(...)module(...,_SU
"BasePanel",_PS)RobGrainProxy=_RM"robGrain.RobGrainProxy"RobGrainSelectCartItem=_RM
"robGrain.component.RobGrainSelectCartItem"RobGrainData=g.mainData.robGrainData HeadIcon=require"ui.headIcon.headIcon"_B(_M,
"ctor",3271)function initPanel(a)a.panel=g.baseJsonUI:new"UI_robGrain_selectCart_panel"a:addWidget(a.panel)a.selectCarts={}a:
initComp()a:addDataToUI()a:setOutSideClose(true)end function initComp(a)a.showImg=a.panel:getUIByName"Image_show"a.inviteName
=a.panel:getUIByName"Label_name"a.inviteFc=a.panel:getUIByName"Label_fc"a.callItem=a.panel:getUIByName"Image_callItem"a.
callGold=a.panel:getUIByName"Image_callGold"a.callCostLab=a.panel:getUIByName"Label_callCost"a.refreshCostPnl=a.panel:
getUIByName"Panel_refreshCost"a.refreshItem=a.panel:getUIByName"Image_refreshItem"a.refreshGold=a.panel:getUIByName
"Image_refreshGold"a.refreshCostLab=a.panel:getUIByName"Label_refreshCost"a.refreshNumLab=a.panel:getUIByName
"Label_refreshNum"a.helperPnl=a.panel:getUIByName"Panel_helper_profile"g.util.addLabelStrokeHex(a.callCostLab,"82240f",1)g.
util.addLabelStrokeHex(a.panel:getUIByName"Label_call","82240f",1)g.util.addLabelStrokeHex(a.panel:getUIByName"Label_refresh"
,"82240f",1)g.util.addLabelStrokeHex(a.refreshCostLab,"82240f",1)g.util.addLabelStrokeHex(a.refreshNumLab,"82240f",1)g.util.
addLabelStrokeHex(a.panel:getUIByName"Label_title","4f2000",1)a.panel:getUIByName"Button_invite":enableTitleStroke(ccc3(0x82,
0x24,0x0f),1,true)a.panel:getUIByName"Button_start":enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a:createCartSelectList()a.
panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function createCartSelectList(a)for b=
1,5 do local c=RobGrainSelectCartItem:new()local d=g.databaseManager.robGrainCartReader:getRowById(b)c:setData(d)a.showImg:
addChild(c)c:setPosition(ccp(6+178*(b-1),14))a.selectCarts[b]=c end end function addDataToUI(a)a:refreshData()a:regNote()end
function refreshData(a)if not RobGrainData.car_tid or tonumber(RobGrainData.car_tid)<=0 then RobGrainData.car_tid=1 end RobGrainData.refresh_car_num=tonumber(RobGrainData.refresh_car_num)or 0 local b=g.databaseManager.robGrainConfigReader:getRowById(1)local c=g.databaseManager.
robGrainCartReader:getRowById(RobGrainData.car_tid)local d=a.robGrainProxy.invite if d then a.helperPnl:setVisible(true)a.
inviteName:setText(d.uname)a.inviteFc:setText(d.fight_force)local e=HeadIcon:new()local f={utid=d.utid,size=100,quality=d.
quality,fashionId=d.dress_id}e:setData(f)a:addHelperHead(e)else a.helperPnl:setVisible(false)end if RobGrainData.
refresh_car_num<b.free_refresh_num then a.refreshState=1 a.refreshCostPnl:setVisible(false)a.refreshNumLab:setVisible(true)a.
refreshNumLab:setText(string.format(lang"translate_1257",b.free_refresh_num-RobGrainData.refresh_car_num))else a.
refreshCostPnl:setVisible(true)a.refreshNumLab:setVisible(false)local h=g.mainData.bagData:getNumByTempId(c.cost_item[1][2])
local i=c.cost_item[1][3]if h<i then a.refreshState=3 a.refreshCost=c.cost_copper[1][3]a.refreshItem:setVisible(false)a.
refreshGold:setVisible(true)a.refreshCostLab:setText(c.cost_copper[1][3])else a.refreshState=2 a.refreshItem:setVisible(true)
a.refreshGold:setVisible(false)a.refreshCostLab:setText(string.format("%d/%d",h,c.cost_item[1][3]))end end local j=g.mainData
.bagData:getNumByTempId(b.call_orangeGrainCar_item[1][2])local k=b.call_orangeGrainCar_item[1][3]if j<k then a.callState=2 a.
callCost=b.call_orangeGrainCar_gold[1][3]a.callItem:setVisible(false)a.callGold:setVisible(true)a.callCostLab:setText(b.
call_orangeGrainCar_gold[1][3])else a.callState=1 a.callItem:setVisible(true)a.callGold:setVisible(false)a.callCostLab:
setText(string.format("%d/%d",j,b.call_orangeGrainCar_item[1][3]))end for l=1,5 do a.selectCarts[l]:setSelected(false)end a.
selectCarts[RobGrainData.car_tid]:setSelected(true)end function createTabEvent(a)local b={}b.Button_invite=function()g.
moduleManager.open(g.panelNameConst.robGrainInvitePanel)end b.Button_call=function()if a.callState==2 then local b=g.
databaseManager.robGrainConfigReader:getRowById(1)if false then g.alertSuspend:showAlert(string.format(lang"translate_1258",b
.goldCall_vip))return end if RobGrainData.car_tid>=4 then g.alertSuspend:showAlert(lang"translate_386")return end if g.
mainData.userdata.gold<a.callCost then g.alertSuspend:showAlert(lang"world_team_23")return end local c=function()a.
robGrainProxy:callCart(a.callState,a.callCost,function()a:refreshData()end)end local d={sureCb=c,tip1=string.format(lang
"translate_1259",a.callCost),tip2=lang"translate_1260",spendNum=a.callCost}g.moduleManager.open(g.panelNameConst.
spendGoldPanel,d)else a.robGrainProxy:callCart(a.callState,a.callCost,function()a:refreshData()end)end end b.Button_refresh=
function()if a.refreshState==3 and not a.robGrainProxy.ignoreRefreshCost then if RobGrainData.car_tid>=5 then g.alertSuspend:
showAlert(lang"translate_1261")return end if g.mainData.userdata.gold<a.refreshCost then g.alertSuspend:showAlert(lang
"world_team_23")return end local b=function()a.robGrainProxy:refreshCart(a.refreshState,a.refreshCost,function()a:
refreshData()end)end local c={cb=b,tip1=string.format(lang"translate_1259",a.refreshCost),tip2=lang"translate_1262"}g.
moduleManager.open(g.panelNameConst.robGrainRefreshHintPanel,c)else a.robGrainProxy:refreshCart(a.refreshState,a.refreshCost,
function()a:refreshData()end)end end b.Button_start=function()a.robGrainProxy:startConvey(function(b)if b then a:close()else
a:refreshData()end end)end return b end function createTabSound(a)local b={}b.Button_invite=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_call=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_refresh=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_start=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function getName(a)return g.panelNameConst.
robGrainSelectCartPanel end function clear(a)a:removeHelperHead()a:removeNote()super.clear(a)end function regNote(a
)regNotification(g.noteConst.ROB_GRAIN_INVITE_PLAYER_CHG,a.refreshData,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.
refreshData,a)end function removeNote(a)removeNotification(g.noteConst.ROB_GRAIN_INVITE_PLAYER_CHG,a)removeNotification(g.
noteConst.BAG_DATA_CHANGE,a)end function addHelperHead(a,b)a.profile=b if a.profile then a.helperPnl:addChild(a.profile)end
end _B(_M,"removeHelperHead",3476)end)_R("game/modules/robGrain/RobGrainSendOfferPanel",function(...)module(...,_SU
"BasePanel",_PS)RobGrainProxy=_RM"robGrain.RobGrainProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RobGrainSendOfferItem=_RM"robGrain.component.RobGrainSendOfferItem"EditBox=_RU"EditBox"robGrainData=g.mainData.robGrainData
function ctor(a,b,c)super.ctor(a,b)a.robGrainProxy=RobGrainProxy:ins()a.robGrainProxy:getCanOfferList(function()a:initPanel()
end)end function initPanel(a)a.panel=g.baseJsonUI:new("UI_robGrain_send_offer_panel")a:addWidget(a.panel)a:initComp()a:
initServer()a:setOutSideClose(true)end function initServer(a)local b=g.mainData.userdata.server_id for c,d in ipairs(
robGrainData.server_list)do if b==d.server_id then a:setServer(d)break end end end function initComp(a)local b=a.panel:
getUIByName("ListView_main")a.serverBtn=a.panel:getUIByName("Button_choose_server")a.searchBtn=a.panel:getUIByName(
"Button_search")a.inputBg=a.panel:getUIByName("Image_imput_bg")g.util.addLabelStrokeHex(a.panel:getUIByName("Label_title"),
"4f2000",1)a.serverBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.searchBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,
true)b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:
regUI(b,RobGrainSendOfferItem,124,10,1,866,0)a:createInputBox()a:refreshListview()a.panel:addEvent(a:createTabEvent())a.panel
:addTouchBeginSoundMap(a:createTabSound())a:regNote()end function createInputBox(a)local b=string.format(
"%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.inputBox=EditBox:new(CCSizeMake(430,40),nil,true)a.inputBox:
setPosition(ccp(0,0))a.inputBox:setAnchorPoint(ccp(0.5,0.5))a.inputBox:setPlaceHolder(lang("ui_3924"))a.inputBox:setText("")a
.inputBox:setFont("FZY4JW--GB1-0.ttf",24)a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))a.inputBox:setMaxLength(16)a.inputBox:
setInputMode(kEditBoxInputModeSingleLine)a.inputBox:setReturnType(kKeyboardReturnTypeSend)a.inputBox:setTouchPriority(a:
getTouchPriority())a.inputBg:addNode(a.inputBox)end function refreshListview(a)a.mainLVA:resetData(a.robGrainProxy.
canOfferList)end function createTabEvent(a)local b={}b["Button_search"]=function()if g.mainData.userdata.search_name_close
then g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)return end local b=a.
inputBox:getText()if b==""then g.alertSuspend:showAlert(lang("ui_3924"))else a.robGrainProxy:canOfferListSearch(b,a.server.
server_id,function()a:refreshListview()end)a.inputBox:setText("")end end b["Button_choose_server"]=function()g.moduleManager.
open(g.panelNameConst.robGrainServerListPanel,a)end return b end function setServer(a,b)a.server=b a.serverBtn:setTitleText(b
.server_name)end function onServerChg(a,b)a:setServer(robGrainData.server_list[b.data])end function createTabSound(a)local b=
{}b["Button_search"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_choose_server"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b
end function getName(a)return g.panelNameConst.robGrainSendOfferPanel end _B(_M,"clear",2954)function regNote(a
)regNotification(g.noteConst.ROB_GRAIN_REFRESH_SEND_OFFER_LIST,a.refreshListview,a)regNotification(g.noteConst.
ROB_GRAIN_SET_SEARCH_SERVER,a.onServerChg,a)end function removeNote(a)removeNotification(g.noteConst.
ROB_GRAIN_REFRESH_SEND_OFFER_LIST,a)removeNotification(g.noteConst.ROB_GRAIN_SET_SEARCH_SERVER,a)end end)_R(
"game/modules/robGrain/RobGrainServerListPanel",function(...)module(...,_SU"BasePanel",_PS)RobGrainProxy=_RM
"robGrain.RobGrainProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RobGrainSeverListItem=_RM
"robGrain.component.RobGrainSeverListItem"robGrainData=g.mainData.robGrainData _B(_M,"ctor",2049)function initPanel(a)a.panel
=g.baseJsonUI:new("UI_robGrain_selectServer")a:addWidget(a.panel)g.util.addLabelStrokeHex(a.panel:getUIByName("Label_title"),
"4f2000",1)a:initComp()a:setOutSideClose(true)end function initComp(a)local b=a.panel:getUIByName("ListView_serverList")b:
setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(b,
RobGrainSeverListItem,76,10,2,254,27)a.mainLVA:resetData(robGrainData.server_list)a.panel:addEvent(a:createTabEvent())a.panel
:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createTabEvent",533,"createTabSound",533)function getName(a)return g.
panelNameConst.robGrainServerListPanel end _B(_M,"clear",2251)end)_R("game/modules/robGrain/component/RobGrainCart",function(
...)module(...,_SU"BaseUI",_PS)EffectSpineSprite=require"game.sprite.spineSprite.EffectSpineSprite"robGrainData=g.mainData.
robGrainData RobGrainProxy=_RM"robGrain.RobGrainProxy"_B(_M,"createInstance",199)function ctor(a,b)super.ctor(a,b)a.
robGrainProxy=RobGrainProxy:ins()a.panel=g.baseJsonUI:new"UI_robGrain_cart"a:addChild(a.panel)a.cartPnl=a.panel:getUIByName
"Panel_cart"a.touchPnl=a.panel:getUIByName"Panel_touch"a.nameLab=a.panel:getUIByName"Label_name"a.nameBg=a.panel:getUIByName
"Image_nameBg"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b)a
.data=b a.nameLab:setText(string.format("%s.S%d",b.name,b.server_id%10000))a.nameLab:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(b.quality)))local c=g.databaseManager.robGrainCartReader:getRowById(b.car_tid)local d,e=c.cart_size[1],c
.cart_size[2]a.cartPnl:setPosition(ccp(d/2,0))a.touchPnl:setSize(CCSize(d,e+30))a.nameBg:setPosition(ccp(d/2,e+15))g.
assetManager:loadRes"common/qiangliangTX_jiaoditishi"local f=CCArmature:create"qiangliangTX_jiaoditishi"f:setPosition(ccp(0,0
))a.cartPnl:addNode(f)f:getAnimation():play"qiangliangTX_jiaoditishi"a.selectArmature=f if a.data.isMine then a.
selectArmature:setVisible(true)else a.selectArmature:setVisible(false)end local h="mache"..b.car_tid local i=
EffectSpineSprite:new(h,h)i:setPosition(ccp(0,0))a.cartPnl:addChild(i)i:playAnimation(h.."_donghua",true)a.cartSpine=i if b.
gold_num>0 then g.assetManager:loadRes"common/qiangliangTX_yuanbao"local j=CCArmature:create"qiangliangTX_yuanbao"j:
setPosition(ccp(0,0))a.cartPnl:addNode(j)j:getAnimation():play"qiangliangTX_yuanbao"a.goldArmature=j end end function
setFather(a,b)a.robGrainScene=b end _B(_M,"setSelected",939)function setFilter(a)local b=robGrainData.filterData a:
setVisible(not b[a.data.car_tid])end _B(_M,"clearData",2)function createTabEvent(a)local b={}b.Panel_touch=function()a:
playSoundEffect()if a.data.isMine then g.alertSuspend:showAlert(lang"translate_1266")else function cb()g.moduleManager.open(g
.panelNameConst.robGrainCartDetailPanel)end a.robGrainProxy:getCartData(a.data.car_id,cb)end end return b end function
playSoundEffect(a)AudioEngine.playEffectByID(2)end _B(_M,"createTabSound",1827)function dispose(a)if a.cartSpine then a.
cartSpine:dispose()a.cartSpine=nil end super.dispose(a)end end)_R("game/modules/robGrain/component/RobGrainFilterItem",
function(...)module(...,_SU"BaseListViewCell",_PS)heroLegendBookData=g.mainData.heroLegendBookData function ctor(a,b)super.
ctor(a,b)a.panel=g.baseJsonUI:new("UI_robGrain_choose_item")a:addChild(a.panel)a.nameLab=a.panel:getUIByName("Label_name")a.
bgImg=a.panel:getUIByName("Image_bg")a.selectImg=a.panel:getUIByName("Image_select")a.panel:addEvent(a:createTabEvent())a.
panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.setData(a,b,c)a.nameLab:setText(b.sData.name)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.sData.type)))a.selectImg:setVisible(a.data.bSelect)end
_B(_M,"selectHandle",4544,"createTabEvent",2653,"createTabSound",1984,"dispose",224)end)_R(
"game/modules/robGrain/component/RobGrainInviteItem",function(...)module(...,_SU"BaseListViewCell",_PS)RobGrainProxy=_RM
"robGrain.RobGrainProxy"HeadIcon=_RU"headIcon.headIcon"function ctor(a,b)super.ctor(a,b)a.robGrainProxy=RobGrainProxy:ins()a.
panel=g.baseJsonUI:new("UI_robGrain_invite_item")a:addChild(a.panel)a.profileImg=a.panel:getUIByName("Image_profile")a.
nameLab=a.panel:getUIByName("Label_name")a.lvLab=a.panel:getUIByName("Label_lv")a.guildLab=a.panel:getUIByName("Label_clan")a
.fcLab=a.panel:getUIByName("Label_fighting")a.inviteBtn=a.panel:getUIByName("Button_invite")a.panel:getUIByName(
"Button_invite"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b["Button_invite"]=function()a.robGrainProxy
:setInvitePlayer(a.data)end return b end function createTabSound(a)local b={}b["Button_invite"]=g.soundConst.
SOUND_UI_NORMAL_BACK return b end function setData(a,b,c)super.setData(a,b,c)a.index=c a.nameLab:setText(b.uname)a.lvLab:
setText(b.level)if b.guild_name==""then a.guildLab:setText(lang("ui_2017"))else a.guildLab:setText(b.guild_name)end a.fcLab:
setText(b.fight_force)local d=HeadIcon:new()local e={utid=b.utid,size=100,quality=b.quality,fashionId=b.dress_id}d:setData(e)
a:addUserHead(d)end _B(_M,"clearData",1000,"dispose",1001)function addUserHead(a,b)a.profile=b if a.profile then a.profileImg
:addChild(a.profile)end end _B(_M,"removeUserHead",3476)end)_R("game/modules/robGrain/component/RobGrainOfferListItem",
function(...)module(...,_SU"BaseListViewCell",_PS)RobGrainData=g.mainData.robGrainData RobGrainProxy=_RM
"robGrain.RobGrainProxy"HeadIcon=_RU"headIcon.headIcon"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a,b)super.
ctor(a,b)a.robGrainProxy=RobGrainProxy:ins()a.panel=g.baseJsonUI:new("UI_robGrain_offer_item")a:addChild(a.panel)a.headPnl=a.
panel:getUIByName("Panel_head")a.nameLab=a.panel:getUIByName("Label_name")a.guildLab=a.panel:getUIByName("Label_clanName")a.
fcLab=a.panel:getUIByName("Label_fighting")a.cartNameLab=a.panel:getUIByName("Label_cartName")a.timeLab=a.panel:getUIByName(
"Label_time")a.grainNumLab=a.panel:getUIByName("Label_grainNum")a.panel:getUIByName("Button_attack"):enableTitleStroke(ccc3(
0x82,0x3d,0x0f),1,true)a.headIcon=HeadIcon:new()a.headPnl:addChild(a.headIcon)a.restTimerLab=LessTimeLabelAdapter:new()a.
restTimerLab:regInfo(a.timeLab)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b={}b["Button_attack"]=function()local b=g.mainData.userdata if b.uid==a.data.uid and b.
server_id==a.data.server_id then g.alertSuspend:showAlert(lang("translate_1526"))elseif a.data.end_time<g.timeManager:
getServerTime()then g.alertSuspend:showAlert(lang("translate_1527"))else function cb()g.moduleManager.open(g.panelNameConst.
robGrainCartDetailPanel)end a.robGrainProxy:getCartData(a.data.car_id,cb)end end return b end _B(_M,"createTabSound",1919)
function setData(a,b,c)super.setData(a,b,c)local d={utid=b.utid,size=100,quality=b.quality,fashionId=b.dress_id,frameId=b.
avatar_id,title_id=b.title_id,}a.headIcon:setData(d)local e=g.databaseManager.robGrainCartReader:getRowById(b.car_tid)a.
nameLab:setText(b.name)if b.guild_name==""then a.guildLab:setText(lang("ui_2017"))else a.guildLab:setText(b.guild_name)end a.
fcLab:setText(b.fight_force)a.cartNameLab:setText(e.name)a.restTimerLab:setLessTime(b.end_time-g.timeManager:getServerTime())
local f=RobGrainData:calculateRes(b)a.grainNumLab:setText(f)end _B(_M,"clearData",222)function dispose(a)if a.restTimerLab
then a.restTimerLab:dispose()a.restTimerLab=nil end if a.headIcon then a.headIcon:dispose()a.headIcon:
removeFromParentAndCleanup(true)a.headIcon=nil end super.dispose(a)end end)_R(
"game/modules/robGrain/component/RobGrainRankRewardItem",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropRewardItem=_RU"DropRewardItem"function ctor(a,b)super.ctor(a,
b)a.panel=g.baseJsonUI:new("UI_robGrain_rewardPreview_item")a:addChild(a.panel)a.rankLab=a.panel:getUIByName("Label_rank")a.
rewardLV=a.panel:getUIByName("ListView_rewards")a.rewardLVA=ListViewWithBaseCellAdapter:new()a.rewardLVA:regUI(a.rewardLV,
DropRewardItem,100,10)g.util.addLabelStrokeHex(a.rankLab,"82240f",1)end function setData(a,b,c)super.setData(a,b,c)if b.rank[
1]==b.rank[2]then a.rankLab:setText(string.format(lang("translate_1264"),b.rank[1]))else a.rankLab:setText(string.format(
lang("translate_1265"),b.rank[1],b.rank[2]))end a.rewardLVA:resetData(b.grain_rank_reward)end _B(_M,"clearData",2)function
dispose(a)if a.rewardLVA then a.rewardLVA:dispose()end super.dispose(a)end end)_R(
"game/modules/robGrain/component/RobGrainSelectCartItem",function(...)module(...,_SU"BaseUI",_PS)UIEffectUtil=require
"ui.UIEffectUtil"function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new"UI_robGrain_selectCart_item"a:addChild(a.panel)a.
nameLab=a.panel:getUIByName"Label_name"a.cartImg=a.panel:getUIByName"Image_grainCart"a.bgImg=a.panel:getUIByName"Image_bg"a.
timeLab=a.panel:getUIByName"Label_time"a.rewardLab1=a.panel:getUIByName"Label_reward1"a.rewardLab2=a.panel:getUIByName
"Label_reward2"a.greyPnl=a.panel:getUIByName"Panel_grey"g.assetManager:loadRes"common/qiangliangTX_xuanzekuang"local c=
CCArmature:create"qiangliangTX_xuanzekuang"c:setPosition(ccp(0,0))a.bgImg:addNode(c)c:getAnimation():play
"qiangliangTX_xuanzekuang"a.armature=c end function setData(a,b)a.cartImg:loadTexture(string.format("%s%s.png",g.resPathConst
.Icon,b.icon_image))a.nameLab:setText(b.name)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.type)))if b.
time%60==0 then a.timeLab:setText(string.format(lang"translate_1263",b.time/60))else a.timeLab:setText(g.timeUtil:
getTimeStringBySecond(b.time,true))end a.rewardLab1:setText(b.reward)a.rewardLab2:setText(b.drop_reward[1][3])end _B(_M,
"dispose",224,"createInstance",199)function setSelected(a,b)a.armature:setVisible(b)a.greyPnl:setVisible(not b)end end)_R(
"game/modules/robGrain/component/RobGrainSendOfferItem",function(...)module(...,_SU"BaseListViewCell",_PS)HeadIcon=_RU
"headIcon.headIcon"RobGrainProxy=_RM"robGrain.RobGrainProxy"function ctor(a,b)super.ctor(a,b)a.robGrainProxy=RobGrainProxy:
ins()a.panel=g.baseJsonUI:new("UI_robGrain_send_offer_item")a:addChild(a.panel)a.headPnl=a.panel:getUIByName("Panel_head")a.
nameLab=a.panel:getUIByName("Label_name")a.guildLab=a.panel:getUIByName("Label_clan")a.robNumLab=a.panel:getUIByName(
"Label_robNum")a.fcLab=a.panel:getUIByName("Label_fighting")a.panel:getUIByName("Button_sendOffer"):enableTitleStroke(ccc3(
0x82,0x3d,0x0f),1,true)a.headIcon=HeadIcon:new()a.headPnl:addChild(a.headIcon)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b["Button_sendOffer"]=function()local b=g.
mainData.userdata if a.data.car_id==0 then g.alertSuspend:showAlert(lang("translate_1528"))elseif b.uid==a.data.uid and b.
server_id==a.data.server_id then g.alertSuspend:showAlert(lang("translate_1529"))else a.robGrainProxy:offer(a.data,a.index)
end end return b end function createTabSound(a)local b={}b["Button_sendOffer"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b
end function setData(a,b,c)super.setData(a,b,c)a.index=c local d={utid=b.utid,size=100,quality=b.quality,fashionId=b.dress_id
,frameId=b.avatar_id,title_id=b.title_id,}a.headIcon:setData(d)a.nameLab:setText(string.format("%s.S%d",b.uname,b.server_id%
10000))if b.guild_name==""then a.guildLab:setText(lang("ui_2017"))else a.guildLab:setText(b.guild_name)end a.robNumLab:
setText(b.rob_num)a.fcLab:setText(b.fight_force)end _B(_M,"clearData",2)function dispose(a)if a.headIcon then a.headIcon:
dispose()a.headIcon:removeFromParentAndCleanup(true)a.headIcon=nil end super.dispose(a)end end)_R(
"game/modules/robGrain/component/RobGrainSeverListItem",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a,b)
super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_robGrain_selectServer_cell")a:addChild(a.panel)a.serverName=a.panel:getUIByName(
"Label_serverName")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function
createTabEvent(a)local b={}b["Button_server"]=function()sendNotification(g.noteConst.ROB_GRAIN_SET_SEARCH_SERVER,a.index)g.
moduleManager.close(g.panelNameConst.robGrainServerListPanel)end return b end _B(_M,"createTabSound",1970)function setData(a,
b,c)super.setData(a,b,c)a.index=c a.serverName:setText(b.server_name)end _B(_M,"dispose",224)end)
