local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/royalCity/RoyalCityBaseScene",function()return
function(...)module(...,seeall("ui.BaseScene"),package.seeall)RoyalCityProxy=require("game.modules.royalCity.RoyalCityProxy")
RoyalCityConst=require("game.modules.royalCity.RoyalCityConst")RoyalCityUI=require("game.modules.royalCity.menu.RoyalCityUI")
RoyalCityUI2=require("game.modules.royalCity.menu.RoyalCityUI2")RoyalCityChatMainComponent=require(
"game.modules.royalCity.chat.RoyalCityChatMainComponent")RoyalCityMap=require("game.modules.royalCity.city.RoyalCityMap")
_listenTownPlayerPushes=false _pushCallbacksRegistered=false function dispose(self)self:removePushCallback()if self.ui then
self.ui:dispose()end if self.ui2 then self.ui2:dispose()end if self.royalCityBg then self.royalCityBg:dispose()end if self.
royalCityMap then self.royalCityMap:dispose()end if self.chat then self.chat:dispose()end if self.proxy and self.proxy.
network then self.proxy.network:close()end self.login_result=nil self.inviteLastTimeFlag=false super.dispose(self)end
function ctor(self)super.ctor(self)self.proxy=self.RoyalCityProxy:ins()self.proxy:getImperialCityHost(function(ret)self.proxy
.network.mToken="0"self.login_result=self.proxy.network:connect(ret.ip,ret.port)self:login()end)end function login(self)if
self.login_result then self.proxy:loginRoyalCity(function(ret)self:run()if ret["ret"]=="fail"then g.alertManager:
showConfirmAlert(lang("friend_20"),lang("translate_2335"),lang("friend_18"),function()g.moduleManager.backScene()end)self:
sceneReady()return end self.proxy:enterRoyalCity(function()self:sceneReady()end)end)else g.alertSuspend:showAlert(lang(
"login_14"))end end function initRoyalCityMap(self)self.royalCityMap=self.RoyalCityMap:new()self.mainLayer:addChild(self.
royalCityMap)end function regPushCallback(self)if self._listenTownPlayerPushes then self.proxy.network:regPushCallback(
"town.addPlayer",function(ret)self:onAddPlayer(ret)end)self.proxy.network:regPushCallback("town.delPlayer",function(ret)self:
onDelPlayer(ret)end)self.proxy.network:regPushCallback("town.move",function(ret)self:onMove(ret)end)end self.proxy.network:
regPushCallback("re.imperialcity.receiveChallenge",function(ret)self:onReceiveChallenge(ret)end)regNotification(self.
RoyalCityConst.NOTE_NETWORKCLOSED,self.onClosedEvent,self)regNotification(g.noteConst.NETWORK_CLOSE,self.onClosedEvent,self)
self._pushCallbacksRegistered=true end function removePushCallback(self)if not self._pushCallbacksRegistered then return end
self._pushCallbacksRegistered=false if self.proxy and self.proxy.network then if self._listenTownPlayerPushes then self.proxy
.network:removePushCallback("town.addPlayer")self.proxy.network:removePushCallback("town.delPlayer")self.proxy.network:
removePushCallback("town.move")end self.proxy.network:removePushCallback("re.imperialcity.receiveChallenge")end
removeNotification(self.RoyalCityConst.NOTE_NETWORKCLOSED,self)removeNotification(g.noteConst.NETWORK_CLOSE,self)end function
onClosedEvent(self)local panel=require(g.panelNameConst.reconnectPanel):new()panel:setTouchPriority(-99999)g.layerManager.
loadingLayer:addChild(panel)self.proxy.network:close()end function onReceiveChallenge(self,ret)if self.proxy.
challenge_heroInfo["icuid"]==ret["icuid"]then self.proxy.challenge_time=0 self.ui:clearChallengeTime()self.proxy:onTestAtk(
ret,self.proxy.challenge_heroInfo,true)end end function createLayer(self,class)return class and class:new()or Layout:create()
end function initLayer(self)self.mainLayer=self:createLayer()self.uiLayer=self:createLayer()self.topLayer=self:createLayer()
self:addWidget(self.mainLayer)self:addWidget(self.uiLayer)self:addWidget(self.topLayer)end function initUI(self)self.ui=self.
RoyalCityUI:new()self.uiLayer:addChild(self.ui)self.ui:setPosition(ccp(0,550))self.ui2=self.RoyalCityUI2:new()self.uiLayer:
addChild(self.ui2)self.ui2:setPosition(ccp(1105,40))self.ui2:setMoveFun(function(num)self:btnMoveFun(num)end)end function
initChat(self)self.chat=self.RoyalCityChatMainComponent:new()self.uiLayer:addChild(self.chat)self.chat:setPosition(ccp(845,
350))end end end,true)_R("game/modules/royalCity/RoyalCityBaseStreet",function(...)module(...,_SU"BaseUI",_PS)RoyalCityProxy=
_RM"royalCity.RoyalCityProxy"_includeHeroMotionEffect=false function dispose(a)removeNotification("resetHeroVisible",a)super.
dispose(a)end function ctor(a)super.ctor(a)a.proxy=a.RoyalCityProxy:ins()a.allUsers={}a.npcUsers={}a:initHero(
)regNotification("resetHeroVisible",a.resetHeroVisible,a)end function initHero(a)local b=g.databaseManager.heroReader:
getRowById(g.mainData.userdata.utid)local c=g.mainData.herosData:getMajorHeroInfo()local d=a:getMotionId(b,g.mainData.
userdata["dress_id"])local e={uname=g.mainData.userdata.uname,level=g.mainData.userdata.level,title_id=c:getTitle(),icuid=a.
proxy.self_icuid,}local f={type=g.modelConst.MT_USERSPRITE,motion_id=d,npcData={extra=e},is_scale=1,heroInfo=b,}if a.
_includeHeroMotionEffect then f.motion_effect=g.databaseManager.heroModelReader:getRowById(d)["motion_effect"]end a.hero=a.
RoyalCityHero:new(f)a.hero:setPosition(ccp(a.proxy.initX,a.proxy.initY))a:addChild(a.hero)a.allUsers[a.proxy.self_icuid]=a.
hero end function getMotionId(a,b,c)if c then local d=g.databaseManager.fashionReader:getRowById(c)return d["model"][b.sex]
end return b["motion_id"]end function walkHeroToPos(a,b,c,d)a.hero:walkHeroToPos(ccp(b,c),d)end function getUser(a)return a.
hero:getUser()end function _spawnNpcHero(a,b)local c=b["extra"]local d=g.databaseManager.heroReader:getRowById(c["utid"])
local e={type=g.modelConst.MT_USERSPRITE,motion_id=a:getMotionId(d,c["dress_id"]),npcData=b,is_scale=1,heroInfo=d,}local f=a.
RoyalCityHero:new(e)f:setPosition(ccp(b.x,b.y))a:addChild(f)local h=a.proxy:getFilterByLevel(c["level"])f:setVisible(h.
isSelect)a.allUsers[b.uid]=f a.npcUsers[b.uid]=f end function _removeNpcByUid(a,b)if a.npcUsers[b]and a.npcUsers[b]:
getParent()then a.npcUsers[b]:removeFromParentAndCleanup(true)a.npcUsers[b]=nil a.allUsers[b]=nil end end function
_walkNpcByMovePacket(a,b)local c=b[1]local d,e=a.proxy:unServerPoint(b[3][1])if a.npcUsers[c]and a.npcUsers[c]:getParent()
then a.npcUsers[c]:walkHeroToPos(ccp(d,e))end end function resetHeroVisible(a)for b,c in pairs(a.npcUsers)do local d=a.proxy:
getFilterByLevel(c.npcData["extra"]["level"])c:setVisible(d.isSelect)end end function updataZOrder(a)for b,c in pairs(a.
allUsers)do c:updataZOrder()end end _B(_M,"createInstance",239)end)_R("game/modules/royalCity/RoyalCityConst",function(...
)module(...,_PS)NOTE_CHALLENGE="note_challenge"NOTE_CHALLENGE_TIME="note_challenge_time"NOTE_NETWORKCLOSED=
"note_networkclosed"NOTE_SEND_SELECTSERVER="note_send_SelectServer"NOTE_CHAT_MSG_CHANGE="note_chat_msg_change"
NOTE_CHAT_RECEIVE_MAIN_MSG="note_chat_receive_royalcity_msg"NOTE_CHAT_OPEN_CLOSE_PANEL="note_chat_open_close_panel"
NOTE_BTN_HERO_MOVE="note_btn_hero_move"NOTE_ROYAL_BUILD_STAGE_CHANGE_BY_ID="note_royal_build_stage_change_by_id"
ROYAL_BUILDS_CONTEST=189 ROYAL_BUILDS_WORLDCHAMPION=212 end)_R("game/modules/royalCity/RoyalCityMainScene",function(...
)module(...,_SM"royalCity.RoyalCityBaseScene",_PS)_listenTownPlayerPushes=false function run(a)a:initLayer()a:
initRoyalCityMap()a:initUI()a:initChat()a:regPushCallback()end _B(_M,"onAddPlayer",36,"onDelPlayer",36,"onMove",36)function
btnMoveFun(a,b)sendNotification(a.RoyalCityConst.NOTE_BTN_HERO_MOVE,b)end end)_R("game/modules/royalCity/RoyalCityProxy",
function(...)module(...,_SC"BaseProxy",_PS)HeroFormationInfo=_RS"heroOther.HeroFormationInfo"RoyalCityNetwork=_RM
"royalCity.RoyalCityNetwork"RoyalCityConst=_RM"royalCity.RoyalCityConst"FormationProxy=_RM"formation.FormationProxy"Bit=
require("lib.Bit")ChatConst=g.chatConst function toString(a)return"RoyalCityProxy"end _B(_M,"ins",951)function ctor(a)a.initX
,a.initY=math.random(100,725),math.random(50,300)a.network=RoyalCityNetwork:ins()a.challenge_heroInfo=nil a.challenge_time=0
a.platform={}a.platform["9000"]=lang("translate_2340")a.platform["9001"]=lang("translate_337")a.platform["9002"]=lang(
"translate_2341")a.platform["9003"]="360"a.platform["9004"]="IOS"a.platform["9005"]=lang("translate_2342")a.privateChatRp=
false a.servrList={}a.canSend=true a.worldData={}a.privateData={}a.channel=nil a.self_icuid=nil a:initConfigReader()a:
initFilterLevel()a:setFilterListByHeroList(a.heroList)a.challengeList={}a:regPushCallback()super.ctor(a)end function
getImperialCityHost(a,b)local c=function(a,c)if b then b(a)end end g.network:sendMsg("imperialcity.getImperialCityHost",c)end
function setServerNameList(a,b,c)a.servrList[b]=c end function getServerNameList(a,b)return a.servrList[b]end _B(_M,
"getPlatformByServerId",2500)function regPushCallback(a)local b=function(b)a:_onChallenge(b)end a.network:regPushCallback(
"re.imperialcity.challenge",b)local c=function(b)a:onChatMessage(b)end a.network:regPushCallback(
"re.imperialcity.chatMessage",c)end function _onChallenge(a,b)b["failtime"]=g.timeManager:getServerTime()+a.configReader[
"inviteLastTime"]sendNotification(RoyalCityConst.NOTE_CHALLENGE,b)a.challengeList[b.icuid]=b end function onChatMessage(a,b,
...)local c=b.message.channel local d=a:t_manFullData(c)if c==ChatConst.CHAT_TAB_WORLD then table.insert(a.worldData,b
)sendNotification(RoyalCityConst.NOTE_CHAT_RECEIVE_MAIN_MSG,{["data"]=b,["delete"]=d})else table.insert(a.privateData,b)a.
privateChatRp=true end sendNotification(RoyalCityConst.NOTE_CHAT_MSG_CHANGE,{data=b,delete=d})end _B(_M,"t_manFullData",6080)
function getChallengeList(a)local b={}for c,d in pairs(a.challengeList)do if d["failtime"]>g.timeManager:getServerTime()then
table.insert(b,d)else a.challengeList[d.icuid]=nil end end return b end function getPlatformNameByID(a,b)local c=string.sub(
tostring(b),1,4)if a.platform[c]=="IOS"then return string.format(".S%s",b%10000)end if a.platform[c]then return string.
format(".S%s(%s)",b%10000,a.platform[c])end return string.format(".S%s",b%10000)end function loginRoyalCity(a,b)local c=
function(c,d)a.self_icuid=c["uid"]or 1 b(c,d)end a.network:sendMsg("imperialcity.login",c,{g.mainData.userdata.server_id,g.
mainData.userdata.pid})end function enterRoyalCity(a,b)local c=function(c,d)a.chat_world_time=c["chat_world_time"]a.
chat_person_time=c["chat_person_time"]b(c,d)end a.network:sendMsg("imperialcity.enter",c,{a.initX,a.initY})end function
leaveRoyalCity(a,b)local c=function(c,d)a.challenge_heroInfo=nil a.challenge_time=0 b(c,d)end a.network:sendMsg(
"imperialcity.leave",c)end function moveRoyalCity(a,b,c,d)local e=a:sendServerPoint(b,c)local f=function(a,e)d(b,c)end a.
network:sendMsg("town.move",f,{0,{e}},true)end function getServerList(a,b,c)local d=function(d,e)a:setServerNameList(b,d)c(d)
end a.network:sendMsg("imperialcity.getServerList",d,{b})end function searchUserByUname(a,b,c,d)local e=function(a,b)if a==
"sensitive_word"then g.alertSuspend:showAlert(lang("translate_2427"))return end d(a)end a.network:sendMsg(
"imperialcity.searchUserByUname",e,{b,c})end function getTop(a,b)local c=function(a,c)b(a)end a.network:sendMsg(
"imperialcity.getTop",c)end function getWorldLastMsgs(a,b)local c=function(c,d)a.worldData=c b()end a.network:sendMsg(
"imperialcity.getWorldLastMsgs",c)end function sendWorldMessage(a,b,c,d,e)if a.canSend~=true then g.alertSuspend:showAlert(
lang("chat_30"))return end local f=function(b,c)if b["error_code"]==10000 then a:restartTimer()if e then e(b)end elseif b[
"error_code"]==11111 then ptint(b["ban_end_time"])end end a.network:sendMsg("imperialcity.sendWorldMessage",f,{b,c,d})end
function sendPersonMessage(a,b,c,d,e,f,h,i)if a.canSend~=true then g.alertSuspend:showAlert(lang("chat_30"))return end local
j=false local k=function(c,d)a:onSendPersonMessage(c,d,b,e,f,h)i(c)end a.network:sendMsg("imperialcity.sendPersonMessage",k,{
b,c,d,j})end function onSendPersonMessage(a,b,c,d,e,f,h)if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then a:restartTimer()
local i=""if h then i=a:getPlatformNameByID(h)end local j={}local k={}local l={}local m=g.mainData.userdata l.type=c[2]l.
message=b.message l.channel=ChatConst.CHAT_TAB_PRIVATE k.uid=m.uid k.uname=m.uname k.channel=ChatConst.CHAT_TAB_PRIVATE k.
utid=m.utid k.time=g.timeManager:getServerTime()k.vip=m.vip k.toName=e..i k.quality=g.mainData.herosData:getMajorHeroInfo():
getQuality()k.toQuality=f k.dress_id=m.dress_id k.avatar_id=m.avatar_id k.server_id=m.server_id k.icuid=a.self_icuid k.
title_id=g.mainData.playerTitleData:getMyTitle()j.message=l j.user_info=k local n=a:t_manFullData(ChatConst.CHAT_TAB_PRIVATE)
table.insert(a.privateData,j)sendNotification(RoyalCityConst.NOTE_CHAT_MSG_CHANGE,{["data"]=j,["delete"]=n})elseif b.
error_code==ChatConst.CHAT_ERRCODE_BAN then g.alertSuspend:showAlert(lang("chat_21"))a:startBan(b.ban_end_time)elseif b.
error_code==ChatConst.CHAT_ERRCODE_OFFLINE then g.alertSuspend:showAlert(lang("chat_22"))elseif b.error_code==ChatConst.
CHAT_ERRCODE_BLACKNAME then g.alertSuspend:showAlert(lang("chat_23"))elseif b.error_code==ChatConst.CHAT_ERRCODE_ILLEGAL then
g.alertSuspend:showAlert(lang("chat_24"))elseif b.error_code==ChatConst.CHAT_ERRCODE_NONAME then g.alertSuspend:showAlert(
lang("chat_25"))end end function challenge(a,b,c)if a:isChallengeTimeCD()then g.alertSuspend:showAlert(lang("translate_2337")
)return end a.challenge_heroInfo=b local d=function(b,d)a.challenge_time=g.timeManager:getServerTime()+a.configReader[
"inviteLastTime"]sendNotification(RoyalCityConst.NOTE_CHALLENGE_TIME)c(b)end a.network:sendMsg("imperialcity.challenge",d,{b[
"icuid"]})end _B(_M,"restartTimer",4328)function isChallengeTimeCD(a)return a.challenge_time>g.timeManager:getServerTime()end
function receiveChallenge(a,b,c)local d=function(d,e)if d["ret"]=="ok"then a:onTestAtk(d,a.challengeList[b])c(d)elseif d[
"ret"]=="offline"then g.alertSuspend:showAlert(lang("translate_2343"))elseif d["ret"]=="fail"then g.alertSuspend:showAlert(
lang("translate_2344"))end end a.network:sendMsg("imperialcity.receiveChallenge",d,{b})end function sendGetOtherPositionInfo(
a,b)a.network:sendMsg("imperialcity.getFormationInfo",function(b,c)a:onGetOtherPositionInfo(b,c)end,{b})end _B(_M,
"onGetOtherPositionInfo",5247)function onTestAtk(a,b,c,d)local e={}e["fightReport"]=b["battle_record"]e["fightReportId"]=b.
brid local f=g.mainData.herosData:getMajorHeroInfo()if d then e["oppoInfo"]={name=g.mainData.userdata.uname,fc=g.mainData.
userdata.fc,htid=g.mainData.userdata.utid,quality=f:getQuality()}e["myInfo"]={name=c["uname"],fc=c["fight_force"],htid=c[
"utid"],quality=c["quality"]}else e["myInfo"]={name=g.mainData.userdata.uname,fc=g.mainData.userdata.fc,htid=g.mainData.
userdata.utid,quality=f:getQuality()}e["oppoInfo"]={name=c["uname"],fc=c["fight_force"],htid=c["utid"],quality=c["quality"]}
end g.battleManager:creatFight(g.fightConst.ROYALCITY_FIGHT,e)end _B(_M,"t_toMultiTxtTable",8279)function sendServerPoint(a,b
,c)local d=a:lshift(b,16)local e=Bit:b_or(d,c)return e end function unServerPoint(a,b)local c=a:rshift(b,16)local d=b%0x10000
return c,d end function rshift(a,b,c)if c<0 then return a:lshift(b,-c)end return math.floor(b%2^32/2^c)end function lshift(a,
b,c)if c<0 then return a:rshift(b,-c)end return(b*2^c)%2^32 end function initConfigReader(a)a.configReader=g.databaseManager.
royalCityConfigReader:getRowById(1)end function initFilterLevel(a)local b=g.mainData.userdata.levelMax local c=g.mainData.
userdata.level local d=a.configReader["filterStart_level"]local e=a.configReader["filter_level"]local f=0 a.filterArr={}while
(d<b)do local h=d+e if h>b then h=b end local i=true local j={type={d+f,h},isSelect=i}table.insert(a.filterArr,j)d=h if f==0
then f=1 end end end function getFilterList(a)return a.filterArr end function getFilterByLevel(a,b)for c,d in ipairs(a.
filterArr)do if d.type[1]<=b and d.type[2]>=b then return d end end LuaAssert(nil,
"*****通过等级筛选显示*没找到所在等级段*****"..b)return nil end function setFilterListByHeroList(a,b)a.
heroFilterList={}end _B(_M,"essentialData",37)function getBuildingsTabData(a)local b=a.configReader["frontBuild_pic"]local c=
a.configReader["frontBuild_position"]local d=a.configReader["frontBuildShadow_pic"]local e=a.configReader[
"frontBuildShadow_position"]local f=a.configReader["frontBuildEffect_pic"]local g=a.configReader["frontBuildEffect_position"]
local h=a.configReader["frontBuildtips_pic"]local i=a.configReader["frontBuildtips_position"]local j=a.configReader[
"function_id"]local k=a.configReader["sound_id"]local l={}for m,n in ipairs(b)do table.insert(l,{icon=n,id=j[m],front=d[m],
sound_id=k[m],pos=c[m],frontPosition=e[m],frontBuildEffect_pic=f[m],frontBuildEffect_position=g[m],frontBuildtips_pic=h[m],
frontBuildtips_position=i[m],})end return l end _B(_M,"removeNotification",2)function chatLimit(a,b)local c=g.mainData.
userdata.level>=a.configReader["chat_level"]if not c and not b then g.alertSuspend:showAlert(string.format(lang(
"translate_2413"),a.configReader["chat_level"]))end return c end end)_R("game/modules/royalCity/RoyalCityScene",function(...
)module(...,_SM"royalCity.RoyalCityBaseScene",_PS)RoyalCityBg=_RM"royalCity.town.RoyalCityBg"_listenTownPlayerPushes=true
function run(a)a:initLayer()a:initCityBg()a:initUI()a:initChat()a:regPushCallback()end function hideScene(a)a:
_addTransparentBlock()a:removePushCallback()a:removeNoter()end function backScene(a)a:_removeTransparentBlock()a:
regPushCallback()a:addNoter()end function onAddPlayer(a,b)for c,d in ipairs(b)do a.royalCityBg:addPlayer(d)end end function
onDelPlayer(a,b)for c,d in ipairs(b)do a.royalCityBg:delPlayer(d)end end function onMove(a,b)a.royalCityBg:onMove(b)end
function btnMoveFun(a,b)a.royalCityBg:btnMoveFun(b)end function initCityBg(a)a.royalCityBg=a.RoyalCityBg:new()a.mainLayer:
addChild(a.royalCityBg)end end)_R("game/modules/royalCity/chat/RoyalCityChatItem",function(...)module(...,_SM"chat.ChatItem",
_PS)RoyalCityProxy=_RM"royalCity.RoyalCityProxy"_B(_M,"dispose",224)function ctor(a,b)a.proxy=RoyalCityProxy:ins()super.ctor(
a,b)end function setData(a,b)local c=b.user_info local d=b.message local e=HeadIcon:new()local f={utid=c.utid,size=70,quality
=c.quality,fashionId=c.dress_id,frameId=c.avatar_id,title_id=c.title_id,}e:setData(f)a:addUserHead(e)if c.uid==g.mainData.
userdata.uid then a.profilePnl:setTouchEnabled(false)else a.profilePnl:setTouchEnabled(true)a.profilePnl:
addTouchEventListener(function(a,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g
.moduleManager.open(g.panelNameConst.royalCityPlayerInfoPanel,{npcData={extra=b.user_info},heroInfo=b})end end)end local h={}
local i={}local j=""if c["server_id"]then j=a.proxy:getPlatformNameByID(c["server_id"])end i.type=RichTextConst.
TYPE_NORMAL_TEXT if c.uid==g.mainData.userdata.uid then if a.proxy.channel==CHATCONST.CHAT_TAB_PRIVATE then i.text=string.
format(lang("chat_1"),c.toName)i.color=ccc3(g.qualityColourConst.getColourByQualityId(c.toQuality))else i.text=c.uname..j i.
color=ccc3(g.qualityColourConst.getColourByQualityId(c.quality))end else i.text=c.uname..j i.color=ccc3(g.qualityColourConst.
getColourByQualityId(c.quality))end table.insert(h,i)if c.vip~=0 then local k={}local l=g.baseNumberImage:new(g.
numberImageConst.VIP_TYPE,-2)l:setText(c.vip)l:setPosition(ccp(56-l:getWidth()/2,2))a.VIPComp=a:createVIPComp()a.VIPComp:
addChild(l)k={type=RichTextConst.TYPE_CUSTOM,node=a.VIPComp}table.insert(h,k)end local m={type=RichTextConst.TYPE_NORMAL_TEXT
,text=":"}table.insert(h,m)local n,o if d.type==CHATCONST.NORMAL_MSG then n=ChatProxy:t_toMultiTxtTable(d.message)for p,q in
ipairs(n)do if q.type==1 then local r={type=RichTextConst.TYPE_NORMAL_TEXT,text=q.cont}table.insert(h,r)elseif q.type==2 then
local s={type=RichTextConst.TYPE_CUSTOM,node=g.richTextUtil:createExpressionById(q.cont,30)}table.insert(h,s)end end else n=d
.message if d.type==CHATCONST.VOICE_MSG then local t={type=g.modelConst.MT_NORMALEFFECT,motion_id="yuyin",path="chat/"}o=g.
baseJsonUI:new("UI_chat_voiceComp")a.bubleImg=o:getUIByName("Image_buble")a.voiceTimeLab=o:getUIByName("Label_time")a.
voiceTimeLab:setText(string.format(lang("chat_2"),math.floor(n.time/1000)))a.yuyinArma=g.actionDisplayManager:
getActionSprite(t)a.bubleImg:addNode(a.yuyinArma)a.yuyinArma:setPosition(ccp(POSCONST.YUYINFRAME.x,POSCONST.YUYINFRAME.y))a.
yuyinArma:setAnchorPoint(0,0)a.yuyinArma:playArmature("stop")local function u(b,c)if c==TOUCH_EVENT_ENDED then a:
voiceBubleHandler(1,n.id)end end a.bubleImg:addTouchEventListener(u)local v={type=RichTextConst.TYPE_CUSTOM,node=o}table.
insert(h,v)elseif d.type==CHATCONST.BATTLE_MSG then local w=string.format("[%s VS %s]",n.myInfo.name,n.friendInfo.name)local
x={type=RichTextConst.TYPE_NORMAL_TEXT,text=w}table.insert(h,x)local y=ImageView:create()y:loadTexture(string.format(
"%sbutton/public_button_chakanzhanbao.png",g.resPathConst.PublicSource))y:setAnchorPoint(ccp(0,0))y:setTouchEnabled(true)
local z=function(b,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)y:setScale(
1.1)elseif c==TOUCH_EVENT_ENDED then y:setScale(1)a.proxy.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(a)g.
battleManager:playRoyalCityFightReport(a,n)end,{n.fightReportId})elseif c==TOUCH_EVENT_CANCELED then y:setScale(1)end end y:
addTouchEventListener(z)local A={type=RichTextConst.TYPE_CUSTOM,node=y}table.insert(h,A)elseif d.type==CHATCONST.ENVELOPE_MSG
then local B o=g.baseJsonUI:new("UI_chat_envelopeComp")local C=o:getUIByName("Image_buble")local D={}B={type=RichTextConst.
TYPE_NORMAL_TEXT,text=n.message}table.insert(D,B)local E=Button:create()E:loadTextureNormal(string.format(
"%sbutton/public_button_qianghongbao.png",g.resPathConst.PublicSource))local function F(b,c)if c==TOUCH_EVENT_ENDED then
EnEnvelopeProxy:openEnvelope(n.eid,a.proxy.channel)end end E:addTouchEventListener(F)B={type=RichTextConst.TYPE_CUSTOM,node=E
}table.insert(D,B)local G={fontSize=22}a.envelopeText=g.richTextUtil:createRichTextFromTable(D,nil,G)local H=a.envelopeText:
getContentSize()local I={}if H.width<=300 then I={width=H.width,height=H.height}else I={width=300,height=56}a.envelopeText:
setSize(CCSizeMake(I.width,I.height))a.envelopeText:ignoreContentAdaptWithSize(false)end a.envelopeText:setAnchorPoint(ccp(0,
0.5))a.envelopeText:setPosition(ccp(78,0))C:addChild(a.envelopeText)C:setSize(CCSizeMake(90+I.width,70))local J={type=
RichTextConst.TYPE_CUSTOM,node=o}table.insert(h,J)end end local K={fontSize=22}a.text=g.richTextUtil:createRichTextFromTable(
h,nil,K)a.panel:addChild(a.text)a.text:setAnchorPoint(ccp(0,0.5))a.text:setPosition(ccp(POSCONST.MSG.x,POSCONST.MSG.y))end
end)_R("game/modules/royalCity/chat/RoyalCityChatMainComponent",function(...)module(...,_SU"BaseUI",_PS)ChatProxy=_RM(
"chat.ChatProxy"):ins()ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ChatMainItem=_RM"chat.ChatMainItem"
RoyalCityConst=_RM"royalCity.RoyalCityConst"FrameRate=60 function ctor(a,...)super.ctor(a,options,...)a.panel=g.baseJsonUI:
new("UI_chat_mainItem")a:addChild(a.panel)a.visible=true a:initUI()end _B(_M,"initUI",819,"initComp",7522,"onReceiveMainMSG",
7558)function onOpenClosePanel(a)a.panel:setVisible(not a.visible)end _B(_M,"createInstance",248,"dispose",993)function
regNote(a)regNotification(RoyalCityConst.NOTE_CHAT_RECEIVE_MAIN_MSG,a.onReceiveMainMSG,a)regNotification(RoyalCityConst.
NOTE_CHAT_OPEN_CLOSE_PANEL,a.onOpenClosePanel,a)end function removeNote(a)removeNotification(RoyalCityConst.
NOTE_CHAT_RECEIVE_MAIN_MSG,a)removeNotification(RoyalCityConst.NOTE_CHAT_OPEN_CLOSE_PANEL,a)end function funcName(a,b,...)end
end)_R("game/modules/royalCity/chat/RoyalCityChatPanel",function(...)module(...,_SU"BasePanel",_PS)RoyalCityConst=_RM
"royalCity.RoyalCityConst"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ChatItem=_RM
"royalCity.chat.RoyalCityChatItem"TabButtonList=_RU"TabButtonList"RichTextConst=g.richTextConst ChatConst=g.chatConst
CHAT_INPUT_LIMIT=ChatConst.CHAT_INPUT_LIMIT INPUTBGCONST1={x=10,y=5,w=300,h=48}INPUTBGCONST2={x=140,y=5,w=200,h=48}
PERSONALNAMELABELCONST={x=269,y=55}INPUTBOXCONST1={x=5,y=4,w=INPUTBGCONST1.w-10,h=40}INPUTBOXCONST2={x=5,y=4,w=INPUTBGCONST2.
w-10,h=40}RoyalCityProxy=_RM"royalCity.RoyalCityProxy"function ctor(a,b,c)super.ctor(a,b,c)a.proxy=RoyalCityProxy:ins()g.
recordUtil.initRecord()a.initData=c or{channel=ChatConst.CHAT_TAB_WORLD}sendNotification(RoyalCityConst.
NOTE_CHAT_OPEN_CLOSE_PANEL)a.proxy:getWorldLastMsgs(function()a:initPanel()a:initComp()a:addNote()end)end function addNote(a
)regNotification(RoyalCityConst.NOTE_CHAT_MSG_CHANGE,a.onNoteReceived,a)regNotification(g.noteConst.CHAT_ADD_FACE,a.onAddFace
,a)end function removeNote(a)removeNotification(RoyalCityConst.NOTE_CHAT_MSG_CHANGE,a)removeNotification(g.noteConst.
CHAT_ADD_FACE,a)end _B(_M,"onAddFace",6252,"onNoteReceived",6605,"reOpen",4782)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_chat_mainPanel_huangcheng")a:addWidget(a.panel)end function initComp(a)local b=a.panel:getUIByName("Button_close")a.
worldBtn=a.panel:getUIByName("Button_world")a.unionBtn=a.panel:getUIByName("Button_union")a.unionBtn:setVisible(false)a.
privateBtn=a.panel:getUIByName("Button_private")local c,d=a.unionBtn:getPositionX(),a.unionBtn:getPositionY()a.privateBtn:
setPosition(ccp(c,d))a.worldBtn:setTitleText(lang("translate_2339"))a.worldRP=a.panel:getUIByName("Image_worldRP")a.unionRP=a
.panel:getUIByName("Image_unionRP")a.privateRP=a.panel:getUIByName("Image_privateRP")a.worldRP:setVisible(false)a.unionRP:
setVisible(true)a.privateRP:setVisible(true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.voiceBtn=a.panel:getUIByName("Button_voice")a.expressionBtn=a.panel:getUIByName("Button_expression")a.
sendBtn=a.panel:getUIByName("Button_send")a.voiceBtn:setVisible(false)a.titleLab=a.panel:getUIByName("Label_title")a.voicePnl
=a.panel:getUIByName("Panel_voice")a.startSpeakBtn=a.panel:getUIByName("Button_startSpeak")a.inputPnl=a.panel:getUIByName(
"Panel_input")a.inputBgImg=a.panel:getUIByName("Image_inputBg")a.privateNameLab=a.panel:getUIByName("Label_privateName")g.
util.addLabelStrokeHex(a.titleLab,"000000",1)a.expressionBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.sendBtn:
enableTitleStroke(ccc3(0,0,0),1,true)a.worldBtn:setTitleOffsetPosition(ccp(0,5))a.unionBtn:setTitleOffsetPosition(ccp(0,5))a.
privateBtn:setTitleOffsetPosition(ccp(0,5))local e=a.panel:getUIByName("ListView_content")e:setDirection(1)e:setTouchEnabled(
true)e:setBounceEnabled(true)e:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_MOVED then if e:
getScrollToPercentVertical()<100 then a.autoMove=false else a.autoMove=true end end end)local f=g.config if(g.layerManager.
is_need_selfAdaptation_bg)then local h=f.visibleSize.height local i=h*g.layerManager.selfAdaptation_scaleX e:setSize(CCSize(f
.visibleSize.width,i-121))else e:setSize(CCSize(f.visibleSize.width,f.visibleSize.height-121))end a.chatContentLVA=
ListViewWithBaseCellAdapter:new()a.chatContentLVA:regUI(e,ChatItem,80,5,1,g.config.fixSize.width,0)local j={}j.x,j.y=a.
voicePnl:getPosition()a.voicePnl:setPosition(ccp(j.x-1136,j.y))a.channelIdToButton={}a.channelIdToButton[ChatConst.
CHAT_TAB_WORLD]=a.worldBtn a.channelIdToButton[ChatConst.CHAT_TAB_GUILD]=a.unionBtn a.channelIdToButton[ChatConst.
CHAT_TAB_PRIVATE]=a.privateBtn a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75)
,ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local k={}k[a.worldBtn]=function()a:tabsBtnHandler(ChatConst.
CHAT_TAB_WORLD)end k[a.unionBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_GUILD)end k[a.privateBtn]=function()a:
tabsBtnHandler(ChatConst.CHAT_TAB_PRIVATE)end a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(k)a.tabButtons:
setDefaultSelect(a.channelIdToButton[a.initData.channel])a:tabsBtnHandler(a.initData.channel)a.voiceShader={}local function
l(b,c)if c==TOUCH_EVENT_BEGAN then a.startSpeakBtn:setColor(ccc3(0x66,0x66,0x66))a.voiceShader.panel=g.baseJsonUI:new(
"UI_chat_voiceShader")a.panel:addChild(a.voiceShader.panel)a.voiceShader.recordPnl=a.voiceShader.panel:getUIByName(
"Panel_record")a.voiceShader.cancelPnl=a.voiceShader.panel:getUIByName("Panel_cancel")a.voiceShader.cancelPnl:setVisible(
false)AudioEngine.pauseAllAudio()g.recordUtil.startRecord()a.voiceShader.volumeSprite=CCSprite:create(string.format(
"%schat/chat_volume.png",g.resPathConst.UiSource))a.voiceShader.volumeBar=a:createProgressBar(a.voiceShader.volumeSprite,0)a.
voiceShader.volumeBar:setPosition(ccp(136,100))a.voiceShader.recordPnl:addNode(a.voiceShader.volumeBar)a.volumeTimer=g.
timerManager:addTimer(0.2,function(...)a:refreshVolume()end,nil,0,nil,nil,0)elseif c==TOUCH_EVENT_MOVED then local d=tolua.
cast(b:getTouchMovePos(),"CCPoint")if(a.startSpeakBtn:hitTest(d)and a.startSpeakBtn:clippingParentAreaContainPoint(d))then a.
voiceShader.cancelPnl:setVisible(false)a.voiceShader.recordPnl:setVisible(true)else a.voiceShader.cancelPnl:setVisible(true)a
.voiceShader.recordPnl:setVisible(false)end elseif c==TOUCH_EVENT_ENDED then a:recordEndHandler()local e,f=g.recordUtil.
stopRecord(true,function(b,c,d)if(tonumber(b)==0 and tonumber(c.ret)==0)then local e={time=d,id=c.id}if a.channel==ChatConst.
CHAT_TAB_WORLD then a.proxy:sendWorldMessage(ChatConst.VOICE_MSG,e)elseif a.channel==ChatConst.CHAT_TAB_GUILD then elseif a.
channel==ChatConst.CHAT_TAB_PRIVATE then if a.initData.toName then a.proxy:sendPersonMessage(ChatConst.VOICE_MSG,e,a.initData
.toName,a.initData.quality,a.initData.server_id)else g.alertSuspend:showAlert(lang("chat_6"))end end else g.alertSuspend:
showAlert(lang("chat_7"))return end end)AudioEngine.resumeAllAudio()elseif c==TOUCH_EVENT_CANCELED then a:recordEndHandler()g
.recordUtil.stopRecord(false)AudioEngine.resumeAllAudio()end end a.startSpeakBtn:addTouchEventListener(l)a.Button_CrossServer
=a.panel:getUIByName("Button_CrossServer")a.Image_CrossServerRed=a.panel:getUIByName("Image_CrossServerRed")a.
Button_CrossServer:setVisible(false)a.Image_CrossServerRed:setVisible(false)end _B(_M,"recordEndHandler",5365)function
tabsBtnHandler(a,b)a.channel=b local c,d if b==ChatConst.CHAT_TAB_WORLD then c=a.proxy.worldData d=lang("translate_2339")
elseif b==ChatConst.CHAT_TAB_GUILD then if not g.mainData.legionData:getGuildID()then g.alertSuspend:showAlert(lang("chat_9")
)end d=lang("chat_10")elseif b==ChatConst.CHAT_TAB_PRIVATE then a.proxy.privateChatRp=false c=a.proxy.privateData d=lang(
"chat_11")end a.proxy.channel=b a.autoMove=true a.titleLab:setText(string.format(lang("chat_12"),d))a.privateRP:setVisible(a.
proxy.privateChatRp)a:refreshInputComp()a.chatContentLVA:setDataAndJumpToPercent(c,100)end function sendHandler(a)if not a.
proxy:chatLimit()then return end local b=a.mainInputField:getText()if g.stringUtil.utfStrLen(b)>CHAT_INPUT_LIMIT then g.
alertSuspend:showAlert(string.format(lang("chat_16"),CHAT_INPUT_LIMIT))return end local c=function()if a.mainInputField then
a.mainInputField:setText("")end end if b~=""then if a.proxy.channel==ChatConst.CHAT_TAB_WORLD then a.proxy:sendWorldMessage(
ChatConst.NORMAL_MSG,b,false,c)elseif a.proxy.channel==ChatConst.CHAT_TAB_PRIVATE then if a.initData.toName then a.proxy:
sendPersonMessage(a.initData.icuid,ChatConst.NORMAL_MSG,b,a.initData.toName,a.initData.quality,a.initData.server_id,c)else g.
alertSuspend:showAlert(lang("chat_18"))end end else g.alertSuspend:showAlert(lang("chat_19"))end end _B(_M,"voiceBtnHandler",
8253)function refreshInputComp(a)if a.mainInputField then a.mainInputField:removeFromParentAndCleanup(true)a.mainInputField=
nil end a.t_text=""if a.channel==ChatConst.CHAT_TAB_PRIVATE then a.inputBgImg:setPosition(ccp(INPUTBGCONST2.x,INPUTBGCONST2.y
))a.inputBgImg:setSize(CCSize(INPUTBGCONST2.w,INPUTBGCONST2.h))local b=CCSizeMake(INPUTBOXCONST2.w,INPUTBOXCONST2.h)local c=
string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.mainInputField=CCEditBox:create(b,CCScale9Sprite:
create(c,CCRect(0,0,4,4),CCRect(1,1,2,2)))a.mainInputField:setPlaceHolder(lang("chat_13"))a.mainInputField:setText("")a.
mainInputField:setFont("FZY4JW--GB1-0.ttf",22)a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)a.mainInputField:setInputMode(
kEditBoxInputModeSingleLine)a.mainInputField:setReturnType(kKeyboardReturnTypeSend)a.inputBgImg:addNode(a.mainInputField)a.
mainInputField:setTouchPriority(a:getTouchPriority()-1)a.mainInputField:setAnchorPoint(ccp(0,0))a.mainInputField:setPosition(
ccp(INPUTBOXCONST2.x,INPUTBOXCONST2.y))local function d(b,c)if c=="ended"then if not a.initData.toName then g.alertSuspend:
showAlert(lang("chat_14"))end end end a.mainInputField:registerScriptEditBoxHandler(d)a.privateNameLab:setVisible(true)if a.
initData.toName then a.privateNameLab:setText(a.initData.toName)a.privateNameLab:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a.initData.quality)))else a.privateNameLab:setText(lang("chat_14"))a.privateNameLab:setColor(g.util.
getColorByString("ffffff"))end else a.inputBgImg:setPosition(ccp(INPUTBGCONST1.x,INPUTBGCONST1.y))a.inputBgImg:setSize(
CCSize(INPUTBGCONST1.w,INPUTBGCONST1.h))local e=CCSizeMake(INPUTBOXCONST1.w,INPUTBOXCONST1.h)local f=string.format(
"%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.mainInputField=CCEditBox:create(e,CCScale9Sprite:create(f,CCRect(0
,0,4,4),CCRect(1,1,2,2)))a.mainInputField:setPlaceHolder(lang("chat_13"))a.mainInputField:setText("")a.mainInputField:
setFont("FZY4JW--GB1-0.ttf",22)a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)a.mainInputField:setInputMode(
kEditBoxInputModeSingleLine)a.mainInputField:setReturnType(kKeyboardReturnTypeSend)a.inputBgImg:addNode(a.mainInputField)a.
mainInputField:setTouchPriority(a:getTouchPriority()-1)a.mainInputField:setAnchorPoint(ccp(0,0))a.mainInputField:setPosition(
ccp(INPUTBOXCONST1.x,INPUTBOXCONST1.y))a.privateNameLab:setVisible(false)end end function createTabEvent(a)local b={}b[
"Button_close"]=function()g.moduleManager.close(a:getName())end b["Button_voice"]=function()if g.mainData.userdata.
chat_barrage_close then g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)return
end a:voiceBtnHandler(true)end b["Button_expression"]=function()if g.mainData.userdata.chat_barrage_close then g.alertManager
:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)return end g.moduleManager.open(g.
panelNameConst.chatFacePanel)end b["Button_send"]=function()if g.mainData.userdata.chat_barrage_close then g.alertManager:
showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)return end a:sendHandler()end return b end
_B(_M,"createTabSound",5107,"setTouchPriorityForSelf",3737,"createProgressBar",5410,"refreshVolume",2441)function dispose(a)a
:removeNote()sendNotification(RoyalCityConst.NOTE_CHAT_OPEN_CLOSE_PANEL)a.proxy.privateChatRp=false super.dispose(a)end
function getName(a)return g.panelNameConst.royalCityChatPanel end end)_R("game/modules/royalCity/city/RoyalCityHero",function
(...)module(...,_SU"BaseUI",_PS)RoyalCityProxy=_RM"royalCity.RoyalCityProxy"PlayerTitleIcon=_RU"PlayerTitleIcon"function
ctor(a,b)super.ctor(a)a.m_speed=200 local c=g.config.designSize a.m_checkRect=CCRect(50,0,2720,342)a.data=b a.proxy=
RoyalCityProxy:ins()a:initHero()a:initPanel()a:addPlayerTitle()a:setData(b)end function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_royalCity_person")a:addChild(a.panel)a.panel_playerTitle=a.panel:getUIByName("Panel_playerTitle")a.panel_role=a.panel:
getUIByName("Panel_role")a.label_name=a.panel:getUIByName("Label_name")a.img_roleShadow=a.panel:getUIByName(
"Image_roleShadow")a.img_roleShadow:setVisible(false)g.util.addLabelStroke(a.label_name,ccc3(0,0,0))a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"initHero",2704)function getUser(a)return a end
function setData(a,b)a.heroInfo=b.heroInfo a.npcData=b.npcData a.title=b.npcData["extra"]["title_id"]local c=""if a.npcData[
"extra"]["server_id"]then c=a.proxy:getPlatformNameByID(a.npcData["extra"]["server_id"])a.img_roleShadow:setVisible(false)end
a.label_name:setText(a.npcData["extra"]["uname"]..c)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.
heroInfo["init_quality"])))a:refreshPlayerTitle()a:initMotionEffect(b)end function initMotionEffect(a,b)a.scale=640/720/1.38
if b.motion_effect and#b.motion_effect>0 then for c,d in ipairs(b.motion_effect)do local e={}e.type=g.modelConst.
MT_NORMALEFFECT e.motion_id=d[1]e.path="MagicEffect/"local f=g.actionDisplayManager:getActionSprite(e)f:setZOrder(d[2])f:
play()f:setScale(a.scale)a:addNode(f)end end end _B(_M,"addPlayerTitle",5321,"refreshPlayerTitle",5603,"createTabEvent",6070,
"touchSelfHero",2,"createTabSound",2005,"updataZOrder",3228,"walkHeroToPos",8110,"checkHeroPos",7964,"setDirection",707,
"createInstance",239)end)_R("game/modules/royalCity/city/RoyalCityMap",function(...)module(...,_SU"BaseUI",_PS)
RoyalCityMapCell=_RM"royalCity.city.RoyalCityMapCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function
ctor(a,b,...)super.ctor(a)a:init()end function init(a)a:initPanel()a:initList()a:setListData()end function initPanel(a)a.
panel=g.baseJsonUI:new("UI_royalCity_royalCityMapBg")a:addChild(a.panel)a.listView_list=a.panel:getUIByName("ListView_bg")a.
listView_list2=a.panel:getUIByName("ListView_bg2")local b=g.config.designSize a.width_new=b.width*g.layerManager.
selfAdaptation_scaleX if a.width_new>1380 then a.listView_list:setVisible(false)a.listView_list2:setVisible(true)a.list=a.
listView_list2 else a.listView_list:setVisible(true)a.listView_list2:setVisible(false)a.list=a.listView_list end end function
initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.list,RoyalCityMapCell,2772)a.
_listViewAdapter:regScorllViewEventCb(a.scorllViewEvent,a)end function scorllViewEvent(a,b,c)if c==
SCROLLVIEW_EVENT_SCROLL_END then a._isScrolling=false elseif c==SCROLLVIEW_EVENT_SCROLLING then a._isScrolling=true else a.
_isScrolling=false end local d=a._listViewAdapter:getCurrentScrollPercent()a.cell=a.cell or a._listViewAdapter:
getCellByIndex(1)if a._isScrolling then if a.cell then a.cell:bgMove(d)end else if a.cell then a.cell:listEndMove(d)end end
end function setListData(a)a._listViewAdapter:resetData({{scrollToPercent=function(b)a:jumpToPercent(b)end}})end function
scrollToPercent(a,b)a._listViewAdapter:scrollToPercent(b,1/60,true)end function jumpToPercent(a,b)a._listViewAdapter:
jumpToPercent(b)end _B(_M,"createInstance",239)function btnMoveFun(a,b)local c=a.street:getUser()local d=c:getPositionX()+b
local e=a.width_new*2 if d<0 or d>e then return end local f=function(c,d)a.street:heroMoveByBtn(b)end a.proxy:moveRoyalCity(
math.floor(d),c:getPositionY(),f)end _B(_M,"dispose",2941)end)_R("game/modules/royalCity/city/RoyalCityMapCell",function(...
)module(...,_SU"BaseListViewCell",_PS)RoyalCityConst=_RM"royalCity.RoyalCityConst"RoyalCityMapStreet=_RM
"royalCity.city.RoyalCityMapStreet"RoyalCityProxy=_RM"royalCity.RoyalCityProxy"RoyalCityBuilding=_RM
"royalCity.town.RoyalCityBuilding"function ctor(a)super.ctor(a)a.bgw={}a.width_new=1136 if g.layerManager.
is_need_selfAdaptation_bg then local b=g.config.designSize a.width_new=b.width*g.layerManager.selfAdaptation_scaleX end a.
sceneWidth=1386 a.proxy=RoyalCityProxy:ins()a.isMapMove=false a.isListMapMove=false a.bgw[1]=2772-a.sceneWidth a.bgw[2]=2000-
a.sceneWidth a.bgw[3]=1800-a.sceneWidth a.bgw[4]=1500-a.sceneWidth a.moveNum=10 a.per=0 a:init()local c=function()a:onTime()
end a.timeId=g.timerManager:addTimer(1/60,c)regNotification(RoyalCityConst.NOTE_BTN_HERO_MOVE,a.onHeroMove,a)end function
init(a)a:initPanel()a:initStreet()a:initBuilding()g.royalCityStateManager:buildingsStageChange()end function initStreet(a)a.
street=RoyalCityMapStreet:new()a:addChild(a.street)a.street:setPosition(ccp(a.panel_touch:getPositionX(),a.panel_touch:
getPositionY()))end function initBuilding(a)a.builds={}local b=a.proxy:getBuildingsTabData()for c,d in ipairs(b)do local e=
RoyalCityBuilding:new(d,c)e:setPosition(ccp(d.pos[1],d.pos[2]))a.bg[1]:addChild(e)a.builds[c]=e end end function
onFrontBuildTipStateChange(a,b)local c=b.data.id local d=b.data.visible a:setFrontBuildTipVisileById(c,d)end function
setFrontBuildTipVisileById(a,b,c)local d=a.builds[b]if d then d:setAssistVisible(c)end end function
onFrontBuildEffectStateChange(a,b)local c=b.data.id local d=b.data.visible a:setFrontBuildEffectVisileById(c,d)end function
setFrontBuildEffectVisileById(a,b,c)local d=a.builds[b]if d then d:setEffectVisible(c)end end function initPanel(a)a.cityBg=g
.baseJsonUI:new("UI_royalCity_mainMap")a:addChild(a.cityBg)a.huangcheng=a.cityBg:getUIByName("Image_huangcheng")a.xx=a.
huangcheng:getPositionX()a.bg={}for b=1,4 do a.bg[b]=a.cityBg:getUIByName("Image_bg"..b)end a.posWorld=a:convertToWorldSpace(
ccp(g.layerManager.sceneLayer:getPositionX(),g.layerManager.sceneLayer:getPositionY()))a.panel_touch=a.cityBg:getUIByName(
"Panel_touch")a.panel_touch:addTouchEventListener(function(b,c)a:onTouchPanel(b,c)end)end function onTouchPanel(a,b,c)if c==
TOUCH_EVENT_ENDED then local d=tolua.cast(b:getTouchEndPos(),"CCPoint")local e=a.panel_touch:convertToNodeSpace(ccp(d.x,d.y))
local f,g=math.ceil(e.x),math.ceil(e.y)a.touchX,a.touchY=f,g if a:chackHeroIsShowPos()then local h=function()a.isHeroMove=
false end a:walkHeroToPos(f,g,h)a.isHeroMove=true a.isListMapMove=false end end end function onHeroMove(a,b)local c=b.data
local d=a.street:getUser()local e,f=d:getPositionX(),d:getPositionY()if a:chackHeroIsShowPos()then local g=function()a.
isHeroMove=false end a:walkHeroToPos(math.floor(e)+c,f,g)a.isHeroMove=true a.isListMapMove=false end end function setData(a,b
,c)super.setData(a,b,c)a.scrollToPercent=b.scrollToPercent end function onTime(a)a:advanceBg()if a.street then a.street:
updataZOrder()end end function advanceBg(a)if a.isListMapMove then return end if not a.isHeroMove then return end if not a.
posWorld then return end if a.scrollToPercent then local b=a.street:getUser()a.posWorld=b:convertToWorldSpace(ccp(g.
layerManager.sceneLayer:getPositionX(),g.layerManager.sceneLayer:getPositionY()))if a.posWorld.x<400 and a.per>0 then if b:
getScaleX()==1 then return end a.per=a.per-.2 a.scrollToPercent(a.per)a:bgMove(a.per)end if a.posWorld.x>725 and a.per<100
then if b:getScaleX()==-1 then return end a.per=a.per+.2 a.scrollToPercent(a.per)a:bgMove(a.per)end end end function
walkHeroToPos(a,b,c,d)local e=function(b,c)local e=function()if d then d()end end a.street:walkHeroToPos(b,c,e)end a.proxy:
moveRoyalCity(math.floor(b),c,e)end function bgMove(a,b)a.per=b for c=2,4 do a.bg[c]:setPositionX((a.bgw[1]*b/100)-(a.bgw[c]*
b/100))if b>=100 then a.bg[c]:setPositionX((a.bgw[1]*b/100)-(a.bgw[c]))end if b<=0 then a.bg[c]:setPositionX(0)end end end
function chackHeroIsShowPos(a)local b=a.street:getUser()a.posWorld=b:convertToWorldSpace(ccp(g.layerManager.sceneLayer:
getPositionX(),g.layerManager.sceneLayer:getPositionY()))return a.posWorld.x>0 and a.posWorld.x<a.width_new end function
listEndMove(a,b)local c=a.street:getUser()a.posWorld=c:convertToWorldSpace(ccp(g.layerManager.sceneLayer:getPositionX(),g.
layerManager.sceneLayer:getPositionY()))if a.posWorld.x>10 and a.posWorld.x<1136 then return end if not a.touchY then a.
touchY=c:getPositionY()end if c:getPositionX()then local d=0 if c:getPositionX()-2772/2>0 then d=700 else d=425 end d=(a.bgw[
1]*b/100)+d local e=function()a.isListMapMove=false end a.isListMapMove=true a:walkHeroToPos(d,a.touchY,e)end end function
dispose(a)if a.timeId~=-1 then a.timeId=g.timerManager:removeTimer(a.timeId)end if a.street then a.street:dispose()end for b,
c in ipairs(a.builds)do c:dispose()end a.builds=nil a.proxy:removeNotification()a.proxy=nil removeNotification(RoyalCityConst
.NOTE_BTN_HERO_MOVE,a)super.dispose(a)end end)_R("game/modules/royalCity/city/RoyalCityMapStreet",function(...)module(...,_SM
"royalCity.RoyalCityBaseStreet",_PS)RoyalCityHero=_RM"royalCity.city.RoyalCityHero"_includeHeroMotionEffect=true function
dispose(a)a:removePushCallback()super.dispose(a)end function ctor(a)super.ctor(a)a:regPushCallback()end function
regPushCallback(a)a.proxy.network:regPushCallback("town.addPlayer",function(b)a:onAddPlayer(b)end)a.proxy.network:
regPushCallback("town.delPlayer",function(b)a:onDelPlayer(b)end)a.proxy.network:regPushCallback("town.move",function(b)a:
onMove(b)end)end function removePushCallback(a)a.proxy.network:removePushCallback("town.addPlayer")a.proxy.network:
removePushCallback("town.delPlayer")a.proxy.network:removePushCallback("town.move")end function onAddPlayer(a,b)for c,d in
ipairs(b)do a:createNpc(d)end end function createNpc(a,b)a:_spawnNpcHero(b)end function onDelPlayer(a,b)for c,d in ipairs(b)
do a:_removeNpcByUid(d.uid)end end function onMove(a,b)a:_walkNpcByMovePacket(b)end end)_R(
"game/modules/royalCity/component/RoyalCityBattleCell",function(...)module(...,_SU"BaseListViewCell",_PS)RoyalCityProxy=_RM
"royalCity.RoyalCityProxy"HeadIcon=_RU"headIcon.headIcon"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"_B(_M,"ctor",2413)
function initPanel(a)a.panel=g.baseJsonUI:new("UI_royalCity_battleItem")a:addChild(a.panel)a.pIcon=a.panel:getUIByName(
"Panel_icon")a.lb_name=a.panel:getUIByName("Label_name")a.lb_level=a.panel:getUIByName("Label_level")a.lb_fightNum=a.panel:
getUIByName("Label_ZhanDouLiNum")a.lb_time=a.panel:getUIByName("Label_time")a.btn_accept=a.panel:getUIByName("Button_accept")
a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._timeLblAdapter=LessTimeLabelAdapter:
new()a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)end function _lessTimerChangeFunc(a,
b)return string.format("%sS",b)end function _lessTimerComplete(a)a.lb_time:setText(lang("translate_2345"))a.btn_accept:
setTouchEnabled(false)g.util:shader(a.btn_accept,1)end function createTabEvent(a)local b={}b["Button_accept"]=function()if g.
timeManager:getServerTime()>=a.failtime then g.alertSuspend:showAlert(lang("translate_2344"))return end a.proxy:
receiveChallenge(a.icuid,function()a.data["isFight"]=true a:receiveChallenge()end)end return b end function createTabSound(a)
local b={}b["Button_accept"]=g.soundConst.SOUND_LOGIN_LOGIN return b end function receiveChallenge(a)g.moduleManager.close(g.
panelNameConst.royalCityBattlePanel)end function setData(a,b,c)a.data=b a.icuid=b.icuid a.failtime=b.failtime local d=a.proxy
:getPlatformNameByID(b.server_id)a.lb_name:setText(b.uname..d)a.lb_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(b["quality"])))a.lb_fightNum:setText(b.fight_force)a.lb_level:setText(b.level)local e=a.failtime-g.
timeManager:getServerTime()if e>0 and not a.data["isFight"]then a._timeLblAdapter:setLessTime(e)a.btn_accept:setTouchEnabled(
true)g.util:shader(a.btn_accept,0)else local f=lang("translate_2345")if a.data["isFight"]then f=lang("translate_2346")end a.
lb_time:setText(f)a.btn_accept:setTouchEnabled(false)g.util:shader(a.btn_accept,1)end a:setUserHead(b)end _B(_M,"setUserHead"
,5762)function addUserHead(a,b)a.profile=b if a.profile then a.profile:setAnchorPoint(CCPoint(.5,.5))a.pIcon:addChild(a.
profile)end end _B(_M,"dispose",3555)end)_R("game/modules/royalCity/component/RoyalCityCopyEndButton",function(...)module(...
,_SM"copy.copyEnd.CopyEndButton",_PS)RoyalCityProxy=_RM("royalCity.RoyalCityProxy"):ins()function setData(a,b,c,d)a._dto=c a.
_isSuccess=d or false local e,f,h if b==1 then e=string.format("%sbutton/public_button_fasongzhanbao.png",g.resPathConst.
PublicSource)if c.battleBtCb then f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)c.battleBtCb()end
else f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)local b={fightReportId=c.fightReportId,battleBg=
g.databaseManager.currentConfigReader:getConfig()["friend_battle_pic"],myInfo={name=c.myInfo.name},friendInfo={name=c.
friendInfo.name}}RoyalCityProxy:sendWorldMessage(4,b)g.alertSuspend:showAlert(lang("shen_43"))a._button:setTouchEnabled(false
)g.util:shader(a._button,1)end end h=false elseif b==2 then e=string.format("%sbutton/public_button_duifangzhengrong.png",g.
resPathConst.PublicSource)f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)if c.isInterService then
FormationProxy:ins():sendGetOtherPositionInfoByMethod(c.formationMsgMethod,c.formationMsgData)else FormationProxy:ins():
sendGetOtherPositionInfo(c.otherUid)end end h=c.isRobot elseif b==3 then if FightProxy:getIsDialog()then h=true else h=false
end e=string.format("%sbutton/public_button_zhandoushuju.png",g.resPathConst.PublicSource)f=function()AudioEngine.
playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)g.moduleManager.open(g.panelNameConst.statisticsPanel,{statisticalInfo=
FightProxy:getStatisticalDataInfo(),userInfo=FightProxy:getUserInfo()})end elseif b==4 then e=string.format(
"%sbutton/public_button_chongbo.png",g.resPathConst.PublicSource)f=function()AudioEngine.playEffectByID(g.soundConst.
SOUND_CHAT_SEND_BTN)a:_replayHandler()end h=c.isRobot elseif b==5 then e=string.format("%sbutton/public_button_chongbo.png",g
.resPathConst.PublicSource)f=function()AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)local b=GameUtil:zipData(
FightProxy:getLoseData())local c={}c["fightReport"]=b c["battle_bg"]=FightProxy._fightBaseData.bgPic c["dto"]=a._dto c[
"isSuccess"]=false g.moduleManager.backScene()g.battleManager:creatFight(g.fightConst.COPY_LOSE_REPORT,c)end h=c.isRobot end
a._button=Button:new{title="",onClick=function()f()end,bgs={e}}a:setSize(a._button:getContentSize())a:addChild(a._button)if h
==true then a._button:setTouchEnabled(false)g.util:shader(a._button,1)end end end)_R(
"game/modules/royalCity/component/RoyalCityFilterCell",function(...)module(...,_SU"BaseListViewCell",_PS)RoyalCityProxy=_RM
"royalCity.RoyalCityProxy"_B(_M,"dispose",965,"ctor",2413)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_royalCity_filterItem")a:addChild(a.panel)a.lb_level=a.panel:getUIByName("Label_level")a.img_chooseBg=a.panel:getUIByName(
"Image_chooseBg")a.img_choose=a.panel:getUIByName("Image_choose")a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)a.data=b local d if a.proxy.onlyYou==b.type[1]then d=
lang("translate_2347")else d=string.format(lang("translate_2348"),b.type[1],b.type[2])end a.lb_level:setText(d)a.img_choose:
setVisible(a.data.isSelect)end function createTabEvent(a)local b={}b["Image_chooseBg"]=function()a:selectHandle()end return b
end function createTabSound(a)local b={}b["Image_chooseBg"]=g.soundConst.SOUND_SELECTED return b end function selectHandle(a)
a.data.isSelect=not a.data.isSelect a.img_choose:setVisible(a.data.isSelect)end end)_R(
"game/modules/royalCity/component/RoyalCitySearchCell",function(...)module(...,_SU"BaseListViewCell",_PS)RoyalCityProxy=_RM
"royalCity.RoyalCityProxy"HeadIcon=_RU"headIcon.headIcon"_B(_M,"ctor",2413)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_royalCity_searchItem")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.panel_rank=a.panel:getUIByName("Panel_rank")a.btn_chat=a.panel:getUIByName("Button_chat")a.btn_battle=a.
panel:getUIByName("Button_battle")a.btn_check=a.panel:getUIByName("Button_check")a.lb_name=a.panel:getUIByName("Label_name")a
.lb_levelNum=a.panel:getUIByName("Label_levelNum")a.lb_fightNum=a.panel:getUIByName("Label_fightNum")a.panel_head=a.panel:
getUIByName("Panel_head")a.vipNumber=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-3)a.panel_rank:addChild(a.
vipNumber)a.vipNumber:setAnchorPoint(ccp(0.5,0.5))a.vipNumber:setScale(0.8)end function setData(a,b,c)a.data=b local d=a.
proxy:getPlatformNameByID(b.server_id)a.lb_name:setText(b.uname..d)a.lb_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(b["quality"])))a.lb_fightNum:setText(b.fight_force)a.lb_levelNum:setText(b.level)a.vipNumber:setText(c)
local e=a.proxy.self_icuid~=b.icuid a.btn_chat:setVisible(e)a.btn_battle:setVisible(e)a.btn_check:setVisible(e)a:setUserHead(
b)end _B(_M,"setUserHead",5762)function addUserHead(a,b)a.profile=b if a.profile then a.profile:setAnchorPoint(CCPoint(.5,.5)
)a.panel_head:addChild(a.profile)end end function createTabEvent(a)local b={}b["Button_chat"]=function()g.moduleManager.open(
g.panelNameConst.royalCityChatPanel,{channel=g.chatConst.CHAT_TAB_PRIVATE,toName=a.data.uname,quality=a.data.quality,
server_id=a.data.server_id,icuid=a.data.icuid})g.moduleManager.close(g.panelNameConst.royalCitySearchPanel)end b[
"Button_check"]=function()a.proxy:sendGetOtherPositionInfo(a.data["icuid"])end b["Button_battle"]=function()a.proxy:
challenge(a.data,function(b)a:challenge(b)end)end return b end function challenge(a,b)g.alertSuspend:showAlert(lang(
"translate_2337"))g.moduleManager.close(g.panelNameConst.royalCitySearchPanel)end function createTabSound(a)local b={}b[
"Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_battle"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"dispose",224)end)_R(
"game/modules/royalCity/component/RoyalCitySelectServerCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(
a,b,...)super.ctor(a)a:initPanel()end _B(_M,"initPanel",6099)function setData(a,b,c)super.setData(a,b,c)a.server_id=b[
"server_id"]a.server_name=b["server_name"]a.cbfun=b["cbfun"]a.lb_serverName:setText(a.server_name)end function
createTabEvent(a)local b={}b["Button_server"]=function()if a.cbfun then a.cbfun(a.server_id,a.server_name)end a:
cellSelectedBySelf()end return b end _B(_M,"createTabSound",1970,"dispose",224)function setSelected(a)a.Button_server:
setBright(false)print("--------选中")end _B(_M,"cancelSelected",1058)end)_R("game/modules/royalCity/menu/RoyalCityUI",
function(...)module(...,_SU"BaseUI",_PS)RoyalCityProxy=_RM"royalCity.RoyalCityProxy"RoyalCityConst=_RM
"royalCity.RoyalCityConst"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function dispose(a)a.proxy=nil if a._timeLblAdapter
then a._timeLblAdapter:dispose()end removeNotification(RoyalCityConst.NOTE_CHALLENGE_TIME,a)super.dispose(a)end function
ctor(a)super.ctor(a)a.proxy=RoyalCityProxy:ins()a:initUI()regNotification(RoyalCityConst.NOTE_CHALLENGE_TIME,a.startTime,a)
end function initUI(a)a.panel=g.baseJsonUI:new("UI_royalCity_mainUI")a:addChild(a.panel)a.inviteTimeDes=a.panel:getUIByName(
"Label_inviteTimeDes")a.inviteTime=a.panel:getUIByName("Label_inviteTime")a.filterDes=a.panel:getUIByName("Label_filterDes")a
.img_timeBg=a.panel:getUIByName("Image_timeBg")g.util.addLabelStrokeHex(a.inviteTimeDes,"000000",1)g.util.addLabelStrokeHex(a
.inviteTime,"000000",1)g.util.addLabelStroke(a.filterDes,ccc3(0x4f,0x20,0))a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.inviteTime,a
._lessTimerChangeFunc,a,a._lessTimerComplete,a)local b=a.proxy.challenge_time-g.timeManager:getServerTime()if b<=0 then b=0 a
.inviteTime:setText("")a.inviteTimeDes:setText("")a.img_timeBg:setVisible(false)else a._timeLblAdapter:setLessTime(b)a.
inviteTimeDes:setText(lang("translate_2349"))a.img_timeBg:setVisible(true)end end function clearChallengeTime(a)a.inviteTime:
setText("")a.inviteTimeDes:setText("")a.img_timeBg:setVisible(false)a._timeLblAdapter:setLessTime(1)end function startTime(a)
a._timeLblAdapter:setLessTime(a.proxy.configReader["inviteLastTime"])a.inviteTimeDes:setText(lang("translate_2349"))a.
img_timeBg:setVisible(true)a.inviteTime:setText(a.proxy.configReader["inviteLastTime"])end function _lessTimerChangeFunc(a,b)
return b end function _lessTimerComplete(a)a.inviteTime:setText("")a.inviteTimeDes:setText("")a.img_timeBg:setVisible(false)
end function createTabEvent(a)local b={}b["Button_back"]=function(...)a.proxy:leaveRoyalCity(function()g.moduleManager.
backScene()end)end b["Button_filter"]=function(...)g.moduleManager.open(g.panelNameConst.royalCityFilterPanel)end return b
end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_filter"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end _B(_M,"createInstance",239)end)_R("game/modules/royalCity/menu/RoyalCityUI2",function(...
)module(...,_SU"BaseUI",_PS)RoyalCityProxy=_RM"royalCity.RoyalCityProxy"RoyalCityConst=_RM"royalCity.RoyalCityConst"
UIEffectUtil=_RU"UIEffectUtil"function dispose(a)a.proxy=nil removeNotification(RoyalCityConst.NOTE_CHALLENGE,a)super.
dispose(a)end function ctor(a)super.ctor(a)a.proxy=RoyalCityProxy:ins()a:initUI()a:setTouchEnabled(true)regNotification(
RoyalCityConst.NOTE_CHALLENGE,a.showInviteBtn,a)end function initUI(a)a.panel=g.baseJsonUI:new("UI_royalCity_mainUI1")a:
addChild(a.panel)a.button_invite=a.panel:getUIByName("Button_invite")a.button_invite:setVisible(false)a.button_left=a.panel:
getUIByName("Button_left")a.button_right=a.panel:getUIByName("Button_right")UIEffectUtil:playBreathing(a.button_left)
UIEffectUtil:playBreathing(a.button_right)a.panel:addEvent(a:createTabEvent2())a.panel:addTouchBeginSoundMap(a:
createTabSound())end function showInviteBtn(a)a.button_invite:setVisible(true)AudioEngine.playEffectByID(544)g.util:
performWithDelay(a.button_invite,function()a.button_invite:setVisible(false)end,a.proxy.configReader["inviteLastTime"])end
function createTabEvent2(a)local b={}b["Button_chat"]=function(...)if a.proxy:isChallengeTimeCD()then g.alertSuspend:
showAlert(lang("translate_2336"))return end g.moduleManager.open(g.panelNameConst.royalCityChatPanel)end b["Button_search"]=
function(...)if a.proxy:isChallengeTimeCD()then g.alertSuspend:showAlert(lang("translate_2336"))return end g.moduleManager.
open(g.panelNameConst.royalCitySearchPanel)end b["Button_invite"]=function(...)if a.proxy:isChallengeTimeCD()then g.
alertSuspend:showAlert(lang("translate_2336"))return end g.moduleManager.open(g.panelNameConst.royalCityBattlePanel)end b[
"Button_left"]=function(...)a.moveFun(-200)end b["Button_right"]=function(...)a.moveFun(200)end return b end function
setMoveFun(a,b)a.moveFun=b end function createTabSound(a)local b={}b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_search"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_invite"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,
"createInstance",239)end)_R("game/modules/royalCity/panel/RoyalCityBattlePanel",function(...)module(...,_SU"BasePanel",_PS)
RoyalCityConst=_RM"royalCity.RoyalCityConst"RoyalCityProxy=_RM"royalCity.RoyalCityProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RoyalCityBattleCell=_RM"royalCity.component.RoyalCityBattleCell"_B(_M,"ctor",3816)function
initPanel(a)a.panel=g.baseJsonUI:new("UI_royalCity_battle")a:addWidget(a.panel)a.listView_list=a.panel:getUIByName(
"ListView_report")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_list,nil,130,10,1,
710,0)a._listViewAdapter:regCellCreater(a._cellCreater,a)end function _cellCreater(a)local b=a._listViewAdapter:
getCellByCellTypeFromPool("RoyalCityBattleCell")if b~=nil then return b end b=RoyalCityBattleCell:new()b:setCellType(
"RoyalCityBattleCell")return b end _B(_M,"addData",36)function refreshListview(a)a._listViewAdapter:resetData(a.proxy:
getChallengeList())end function getName(a)return g.panelNameConst.royalCityBattlePanel end _B(_M,"dispose",2941)end)_R(
"game/modules/royalCity/panel/RoyalCityFilterPanel",function(...)module(...,_SU"BasePanel",_PS)RoyalCityProxy=_RM
"royalCity.RoyalCityProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RoyalCityFilterCell=_RM
"royalCity.component.RoyalCityFilterCell"_B(_M,"dispose",965,"ctor",3816)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_royalCity_filter")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound(
))a.listView_list=a.panel:getUIByName("ListView_show")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:
regUI(a.listView_list,RoyalCityFilterCell,55,10,1,710,0)end function refreshListview(a)a._listViewAdapter:resetData(a.proxy:
getFilterList())end function createTabEvent(a)local b={}b["Button_confirm"]=function()a:clickOutSideHandler(
)sendNotification("resetHeroVisible")end return b end _B(_M,"createTabSound",1933)function getName(a)return g.panelNameConst.
royalCityFilterPanel end end)_R("game/modules/royalCity/panel/RoyalCityPlayerInfoPanel",function(...)module(...,_SU
"BasePanel",_PS)HeadIcon=_RU"headIcon.headIcon"RoyalCityProxy=_RM"royalCity.RoyalCityProxy"function ctor(a,b,c)super.ctor(a,b
) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=RoyalCityProxy:ins()a.data=c a.npcData=a.data.npcData a.extra=a.data.npcData["extra"]a.heroInfo=a.data.heroInfo or g
.databaseManager.heroReader:getRowById(a.extra["utid"])a.icuid=a.extra["icuid"]a:initPanel()a:setData(c)a:setOutSideClose(
true)end function initPanel(a)a.panel=g.baseJsonUI:new("UI_royalCity_playerInfo")a:addWidget(a.panel)a.lb_name=a.panel:
getUIByName("Label_name")a.lb_level=a.panel:getUIByName("Label_level")a.lb_power=a.panel:getUIByName("Label_zhanDouLi")a.
lb_team=a.panel:getUIByName("Label_gongHui")a.Image_icon=a.panel:getUIByName("Image_icon")a.btn_invite=a.panel:getUIByName(
"Button_invite")a.btn_arrangement=a.panel:getUIByName("Button_arrangement")a.btn_chat=a.panel:getUIByName("Button_chat")a.
pl_num=a.panel:getUIByName("Panel_num")a.btn_invite:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_arrangement:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_chat:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(
a.panel:getUIByName("Label_title"),ccc3(0x2d,0x1a,0x08))a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)a.
pl_num:addChild(a.vipNumber)a.vipNumber:setPosition(ccp(1,0))a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function setData(a,b)local c=a.proxy:getPlatformNameByID(a.extra.server_id)a.
lb_name:setText(a.extra["uname"]..c)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.extra.quality or a.
heroInfo["init_quality"])))a.lb_level:setText(a.extra["level"])a.lb_power:setText(a.extra["fight_force"])a.lb_team:setText(a.
extra["guild_name"]or lang("friend_3"))a.vipNumber:setText(a.extra["vip"])local d=a.proxy.self_icuid~=a.icuid a.btn_invite:
setVisible(d)a.btn_arrangement:setVisible(d)a.btn_chat:setVisible(d)a:setUserHead()end _B(_M,"setUserHead",6659)function
createTabEvent(a)local b={}b["Button_chat"]=function()if a.proxy:isChallengeTimeCD()then g.alertSuspend:showAlert(lang(
"translate_2336"))return end g.moduleManager.open(g.panelNameConst.royalCityChatPanel,{channel=g.chatConst.CHAT_TAB_PRIVATE,
toName=a.extra.uname,quality=a.extra.quality,icuid=a.extra.icuid,server_id=a.extra.server_id})a:close()end b[
"Button_arrangement"]=function()if a.proxy:isChallengeTimeCD()then g.alertSuspend:showAlert(lang("translate_2336"))return end
a.proxy:sendGetOtherPositionInfo(a.extra.icuid)end b["Button_invite"]=function()if a.proxy:isChallengeTimeCD()then g.
alertSuspend:showAlert(lang("translate_2336"))return end a.proxy:challenge(a.extra,function(b)g.alertSuspend:showAlert(lang(
"translate_2337"))a:close()end)end return b end _B(_M,"createTabSound",4374)function getName(a)return g.panelNameConst.
royalCityPlayerInfoPanel end _B(_M,"dispose",965)end)_R("game/modules/royalCity/panel/RoyalCitySearchPanel",function(...
)module(...,_SU"BasePanel",_PS)RoyalCitySearchCell=_RM"royalCity.component.RoyalCitySearchCell"ListViewWithBaseCellAdapter=
_RU"ListViewWithBaseCellAdapter"EditBox=_RU"EditBox"RoyalCityProxy=_RM"royalCity.RoyalCityProxy"RoyalCityConst=_RM
"royalCity.RoyalCityConst"function clear(a)removeNotification(RoyalCityConst.NOTE_SEND_SELECTSERVER,a)super.clear(a)end
function ctor(a)super.ctor(a)a.proxy=RoyalCityProxy:ins()a.proxy:getTop(function(b)a.server_id=g.mainData.userdata.server_id
a.listData=b local c=a.proxy:getPlatformByServerId(a.server_id)a.server_list=a.proxy:getServerNameList(c)if a.server_list
then a:init()else a:getServerName(c)end end)end function getServerName(a,b)local c=function(b)a.server_list=b a:init()end a.
proxy:getServerList(b,c)end function init(a)a:initUi()a:initServer()a:createInputBox()a:refreshListview()a:setOutSideClose(
true)regNotification(RoyalCityConst.NOTE_SEND_SELECTSERVER,a.onSelectServer,a)end function initUi(a)a.panel=g.baseJsonUI:new(
"UI_royalCity_search")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound(
))a.listView_list=a.panel:getUIByName("ListView_show")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:
regUI(a.listView_list,RoyalCitySearchCell,130,10,1,710,0)a.inputBg=a.panel:getUIByName("Image_imput_bg")a.btn_server=a.panel:
getUIByName("Button_server")a.panel:getUIByName("Button_search"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.panel:
getUIByName("Button_server"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)g.util.addLabelStroke(a.panel:getUIByName(
"Label_title"),ccc3(0x4f,0x20,0))end _B(_M,"createInputBox",7597)function onSelectServer(a,b,...)a.server_id=b.data[
"server_id"]a.btn_server:setTitleText(b.data["server_name"])end function initServer(a)for b,c in ipairs(a.server_list)do if a
.server_id==c.server_id then a:setServer(c)break end end end function setServer(a,b)a.server=b a.btn_server:setTitleText(b.
server_name)end function createTabEvent(a)local b={}b["Button_search"]=function()if g.mainData.userdata.search_name_close
then g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)return end local b=a.
inputBox:getText()if b==""then g.alertSuspend:showAlert(lang("ui_3924"))else a.proxy:searchUserByUname(a.server_id,b,function
(b)a:refreshListview(b)end)a.inputBox:setText("")end end b["Button_server"]=function()local b=a.proxy:getPlatformByServerId(a
.server_id)g.moduleManager.open(g.panelNameConst.royalCitySelectServerPanel)end return b end function createTabSound(a)local
b={}b["Button_search"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_server"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function refreshListview(a,b)local c=b or a.listData a._listViewAdapter:resetData(c)end function getName(a)return g.
panelNameConst.royalCitySearchPanel end end)_R("game/modules/royalCity/panel/RoyalCitySelectServerPanel",function(...)module(
...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RoyalCityConst=_RM
"royalCity.RoyalCityConst"RoyalCitySelectServerCell=_RM"royalCity.component.RoyalCitySelectServerCell"RoyalCityProxy=_RM
"royalCity.RoyalCityProxy"function ctor(a,b,...)super.ctor(a)a.proxy=RoyalCityProxy:ins()local c=a.proxy:
getPlatformByServerId(g.mainData.userdata.server_id)a.listData=a:getSeverList(c)a:initPanel()end function getSeverList(a,b)
local c=a.proxy:getServerNameList(b)or{}for d,e in ipairs(c)do e["cbfun"]=function(a,b)sendNotification(RoyalCityConst.
NOTE_SEND_SELECTSERVER,{server_id=a,server_name=b})g.moduleManager.close(g.panelNameConst.royalCitySelectServerPanel)end end
return c end function initPanel(a)a.panel=g.baseJsonUI:new("UI_royalCity_selectServer")a:addWidget(a.panel)a.listView_list=a.
panel:getUIByName("ListView_serverList")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.
listView_list,RoyalCitySelectServerCell,76,10,2,255,0)a:refreshListview()a:setOutSideClose(true)end function refreshListview(
a)a._listViewAdapter:resetData(a.listData)end function getName(a)return g.panelNameConst.royalCitySelectServerPanel end
function dispose(a,b,...)super.dispose(a)end end)_R("game/modules/royalCity/town/RoyalCityBg",function(...)module(...,_SU
"BaseUI",_PS)RoyalCityProxy=_RM"royalCity.RoyalCityProxy"RoyalCityStreet=_RM"royalCity.town.RoyalCityStreet"RoyalCityBuilding
=_RM"royalCity.town.RoyalCityBuilding"function dispose(a)if a.timeId~=-1 then a.timeId=g.timerManager:removeTimer(a.timeId)
end if a.street then a.street:dispose()a.street=nil end for b,c in ipairs(a.builds)do c:dispose()end a.builds=nil super.
dispose(a)end function ctor(a,b)a.proxy=RoyalCityProxy:ins()a.bg_x_dis=0 a.touchInterval=2 a.bgw={}a:init()a:initStreet()a:
initBuilding()local c=function()a:sendChangePosition()end a.timeId=g.timerManager:addTimer(1/60,c)end function init(a)a.
cityBg=g.baseJsonUI:new("UI_royalCity_mainMap")a:addChild(a.cityBg)a.huangcheng=a.cityBg:getUIByName("Image_huangcheng")a.
pl_huangcheng=a.cityBg:getUIByName("Panel_huangcheng")a.pl_huangcheng:addTouchEventListener(function(b,c)if c==
TOUCH_EVENT_BEGAN then a.huangcheng:setScale(.9)g.util:shader(a.huangcheng,1,false,true)else local d=false if c==
TOUCH_EVENT_ENDED then a:huangchengFunc()d=true elseif c==TOUCH_EVENT_CANCELED then d=true end if d and a.huangcheng then a.
huangcheng:setScale(1)g.util:shader(a.huangcheng,0)end end end)a.bg={}for b=1,4 do a.bg[b]=a.cityBg:getUIByName("Image_bg"..b
)end a.panel_touch=a.cityBg:getUIByName("Panel_touch")a.panel_touch:addTouchEventListener(function(b,c)a:onTouchPanel(b,c)end
)a.width_new=1136 a.bg_x_dis=0 if(g.layerManager.is_need_selfAdaptation_bg)then local c=g.config.designSize a.width_new=c.
width*g.layerManager.selfAdaptation_scaleX local d=(c.width-a.width_new)/2 a:setPositionX(d)a.bg_x_dis=d end a.newWidth=a.
width_new*2 a.bgw[1]=a.newWidth-a.width_new a.bgw[2]=2000-a.width_new a.bgw[3]=1800-a.width_new a.bgw[4]=1500-a.width_new end
function huangchengFunc(a)g.alertSuspend:showAlert(lang("openfunc_1"))if a.proxy:isChallengeTimeCD()then g.alertSuspend:
showAlert(lang("translate_2336"))return end end function initStreet(a)a.street=RoyalCityStreet:new()a:addChild(a.street)a.
street:setPosition(ccp(a.panel_touch:getPositionX(),a.panel_touch:getPositionY()))end function initBuilding(a)a.builds={}
local b=a.proxy.configReader["frontBuild_pic"]local c=a.proxy.configReader["frontBuild_position"]local d=a.proxy.configReader
["frontBuildShadow_pic"]local e=a.proxy.configReader["frontBuildShadow_position"]for f,g in ipairs(b)do local h=
RoyalCityBuilding:new({icon=g,front=d[f],frontPosition=e[f]})h:setPosition(ccp(c[f][1],c[f][2]))a.bg[1]:addChild(h)a.builds[f
]=h end end function addPlayer(a,b)a.street:createNpc(b)end function delPlayer(a,b)a.street:delPlayer(b)end function onMove(a
,b)a.street:npcMove(b)end function btnMoveFun(a,b)local c=a.street:getUser()local d=c:getPositionX()+b local e=a.width_new*2-
10 if d<20 or d>e then return end local f=function(c,d)a.street:heroMoveByBtn(b)end a.proxy:moveRoyalCity(math.floor(d),c:
getPositionY(),f)end function onTouchPanel(a,b,c)if c==TOUCH_EVENT_ENDED then local d=tolua.cast(b:getTouchEndPos(),"CCPoint"
)local e=a.panel_touch:convertToNodeSpace(ccp(d.x,d.y))local f,g=math.ceil(e.x),math.ceil(e.y)a.touchX,a.touchY=f,g if a.
touchInterval>0 then return end local h=function(b,c)a.street:walkHeroToPos(f,g)end a.proxy:moveRoyalCity(f,g,h)a.
touchInterval=30 end end function sendChangePosition(a)local b=a.street:getUser()a.posWorld=b:convertToWorldSpace(ccp(g.
layerManager.sceneLayer:getPositionX(),g.layerManager.sceneLayer:getPositionY()))if a.posWorld.x<400 then a:moveBg(3)end if a
.posWorld.x>725 then a:moveBg(-3)end a:updataZOrder()if a.touchInterval<0 then return end a.touchInterval=a.touchInterval-1
end function updataZOrder(a)if a.street then a.street:updataZOrder()end end function moveBg(a,b)local c=a.panel_touch:
getPositionX()+b if c>0 then c=0 elseif c<a.width_new-a.newWidth then c=a.width_new-a.newWidth end a.panel_touch:
setPositionX(c)a.street:setPositionX(c)a:sendChangePercentage(c)end function sendChangePercentage(a,b)local c=math.abs(b)/
math.abs(a.width_new-a.newWidth)*100 a:bgMove(c)end function bgMove(a,b)for c=1,4 do a.bg[c]:setPositionX(-(a.bgw[c]*b/100))
if b>=100 then a.bg[c]:setPositionX(-(a.bgw[c]))end if b<=0 then a.bg[c]:setPositionX(0)end end end _B(_M,"createInstance",
239)end)_R("game/modules/royalCity/town/RoyalCityBuilding",function(...)module(...,_SU"BaseUI",_PS)Button=_RU"Button"
RoyalCityProxy=_RM"royalCity.RoyalCityProxy"RoyalCityConst=_RM"royalCity.RoyalCityConst"function dispose(a)a:removeRes(
)removeNotification(RoyalCityConst.NOTE_ROYAL_BUILD_STAGE_CHANGE_BY_ID,a)a.proxy=nil super.dispose(a)end function loadRes(a
)print(a.data.frontBuildEffect_pic,type(a.data.frontBuildEffect_pic))if a.data.frontBuildEffect_pic and a.data.
frontBuildEffect_pic~=0 then g.assetManager:loadRes("common/"..a.data.frontBuildEffect_pic)end end function removeRes(a)if a.
data.frontBuildEffect_pic and a.data.frontBuildEffect_pic~=0 then g.assetManager:removeRes("common/"..a.data.
frontBuildEffect_pic)end end function ctor(a,b,c)super.ctor(a)a.proxy=RoyalCityProxy:ins()a.data=b a.mark_id=c a:loadRes()a:
initlayout()regNotification(RoyalCityConst.NOTE_ROYAL_BUILD_STAGE_CHANGE_BY_ID,a.buildingsStageChange,a)end function
initlayout(a)local b=g.resPathConst.PublicSource.."bg/"local c={b..a.data["icon"]..".png",b..a.data["icon"]..".png",""}a.btn=
Button:new{title="",onClick=nil,bgs=c,}a:addChild(a.btn)a.btn:setScale(0.8)a.btn:addTouchEventListener(function(b,c)if c==
TOUCH_EVENT_BEGAN then if a.data.sound_id and a.data.sound_id~=0 then AudioEngine.playEffectByID(a.data.sound_id)end a.btn:
setScale(0.7)g.util:shader(a.btn,1,false,true)else local d=false if c==TOUCH_EVENT_ENDED then if a.btnFunc then a:btnFunc()
end d=true elseif c==TOUCH_EVENT_CANCELED then d=true end if d and a.btn then a.btn:setScale(0.8)g.util:shader(a.btn,0)end
end end)a.btn:setAnchorPoint(CCPoint(0.5,0))local d=a:_creatFront(a.data["front"],a.data["frontPosition"])a.btn:addChild(d)a:
_creatAssist()a:_creatEffect()end function _creatFront(a,b,c)local d=ImageView:create()d:loadTexture(g.resPathConst.
PublicSource.."bg/"..b..".png")d:setAnchorPoint(CCPoint(0.5,1))d:setPosition(ccp(c[1],c[2]))return d end function
_creatAssist(a)if not a.data.frontBuildtips_pic or a.data.frontBuildtips_pic==0 or a.data.frontBuildtips_pic=="0"or a.data.frontBuildtips_pic==""then return end a.frontBuildtips_pic=ImageView:create()a.frontBuildtips_pic:
loadTexture(g.resPathConst.PublicSource.."icon/"..a.data.frontBuildtips_pic..".png")a.frontBuildtips_pic:setAnchorPoint(
CCPoint(0.5,0.5))a.frontBuildtips_pic:setPosition(ccp(a.data.frontBuildtips_position[1],a.data.frontBuildtips_position[2]))a.
frontBuildtips_pic:setVisible(false)a.btn:addChild(a.frontBuildtips_pic)g.uiEffectUtil:playFloat(a.frontBuildtips_pic,ccp(-10
,-10),ccp(10,10),0.5)end function setAssistVisible(a,b)if not a.frontBuildtips_pic then return end a.frontBuildtips_pic:
setVisible(b)end function _creatEffect(a)if not a.data.frontBuildEffect_pic or a.data.frontBuildEffect_pic==0 then return end
local b=a.btn:getSize()local c,d=a.data.frontBuildEffect_position[1],a.data.frontBuildEffect_position[2]a.
frontBuildEffect_pic=g.uiEffectUtil:playArmature(a.data.frontBuildEffect_pic,nil,ccp(c,d),0,a.btn)a.frontBuildEffect_pic:
setVisible(false)end function setEffectVisible(a,b)if not a.frontBuildEffect_pic or a.frontBuildEffect_pic==0 then return end
a.frontBuildEffect_pic:setVisible(b)end function btnFunc(a,b,...)if a.proxy:isChallengeTimeCD()then g.alertSuspend:showAlert(
lang("translate_2336"))return end if a.mark_id==1 then if a.data.id then g.linkTargetManager:linkById(a.data.id)return end
LuaAssert(a.data.id,"royalCity_config表里没有读取到表数据linkid:"..a.data.id)end if a.mark_id==2 then if a.data.id
then g.linkTargetManager:linkById(a.data.id)return end LuaAssert(a.data.id,
"royalCity_config表里没有读取到表数据linkid:"..a.data.id)end if a.mark_id==3 then g.alertSuspend:showAlert(lang(
"openfunc_1"))return end if a.mark_id==4 then if a.data.id then g.linkTargetManager:linkById(a.data.id)return end LuaAssert(a
.data.id,"royalCity_config表里没有读取到表数据linkid:"..a.data.id)end end function buildingsStageChange(a,b)local c
=b.data.id if c~=a.data.id then return end if c==RoyalCityConst.ROYAL_BUILDS_CONTEST then local d=b.data.is_support_time
local e=b.data.is_going_time a:setAssistVisible(d)a:setEffectVisible(e)end if c==RoyalCityConst.ROYAL_BUILDS_WORLDCHAMPION
then local f=b.data.is_support_time local g=b.data.is_going_time a:setAssistVisible(f)a:setEffectVisible(g)end end _B(_M,
"createInstance",239)end)_R("game/modules/royalCity/town/RoyalCityHero",function(...)module(...,_SU"BaseUI",_PS)
RoyalCityProxy=_RM"royalCity.RoyalCityProxy"PlayerTitleIcon=_RU"PlayerTitleIcon"function ctor(a,b)super.ctor(a)a.m_speed=200
local c=g.config.designSize a.width_new=c.width*g.layerManager.selfAdaptation_scaleX a.m_checkRect=CCRect(50,0,a.width_new*2-
10,342)a.data=b a.proxy=RoyalCityProxy:ins()a:initPanel()a:initHero()a:addPlayerTitle()a:setData(b)end function initPanel(a)a
.panel=g.baseJsonUI:new("UI_royalCity_person")a:addChild(a.panel)a.panel_playerTitle=a.panel:getUIByName("Panel_playerTitle")
a.panel_role=a.panel:getUIByName("Panel_role")a.label_name=a.panel:getUIByName("Label_name")a.img_roleShadow=a.panel:
getUIByName("Image_roleShadow")g.util.addLabelStroke(a.label_name,ccc3(0,0,0))a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"initHero",2704)function getUser(a)return a end function setData(a,b)a.
heroInfo=b.heroInfo a.npcData=b.npcData a.title=b.npcData["extra"]["title_id"]local c=""if a.npcData["extra"]["server_id"]
then c=a.proxy:getPlatformNameByID(a.npcData["extra"]["server_id"])a.img_roleShadow:setVisible(false)end a.label_name:
setText(a.npcData["extra"]["uname"]..c)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo[
"init_quality"])))a:refreshPlayerTitle()end _B(_M,"addPlayerTitle",5321,"refreshPlayerTitle",5603,"createTabEvent",6070,
"touchSelfHero",2,"createTabSound",2005,"updataZOrder",3228,"walkHeroToPos",8110,"checkHeroPos",7964,"setDirection",707,
"createInstance",239)end)_R("game/modules/royalCity/town/RoyalCityStreet",function(...)module(...,_SM
"royalCity.RoyalCityBaseStreet",_PS)RoyalCityHero=_RM"royalCity.town.RoyalCityHero"_includeHeroMotionEffect=false function
createNpc(a,b)if a:npcUsersNum()>=a.proxy.configReader["max_num"]then return end a:_spawnNpcHero(b)end function npcUsersNum(a
)local b=0 for c in pairs(a.npcUsers)do b=b+1 end return b end function delPlayer(a,b)a:_removeNpcByUid(b.uid)end function
npcMove(a,b)a:_walkNpcByMovePacket(b)end function heroMoveByBtn(a,b)a:walkHeroToPos(a.hero:getPositionX()+b,a.hero:
getPositionY())end end)_R("game/modules/royalCity/panel/RoyalCitySelectAndServerPanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RoyalCityProxy=_RM"royalCity.RoyalCityProxy"RoyalCitySelectServerCell=_RM"royalCity.component.RoyalCitySelectServerCell"RoyalCityConst=_RM"royalCity.RoyalCityConst"function ctor(a,b,...)super.ctor(a)a.proxy=RoyalCityProxy:ins()a:initPanel()end function initPanel(a)a.panel=g.baseJsonUI:new("UI_royalCity_serverPanelAndriod")a:addWidget(a.panel)a.lv_platformlist=a.panel:getUIByName("ListView_platformList")a.lv_serverlist=a.panel:getUIByName("ListView_serverList")a:initList()local b=a.proxy:getPlatformByServerId(g.mainData.userdata.server_id)a.serverList=a.proxy:getServerNameList(b)if not a.serverList then a.serverList={}a:refreshServerListview()a:getSeverNameListByPid(b,function()if not a._isDisposed then a:refreshServerListview()end end)else a:refreshServerListview()end a:refreshPlatformListview(b)a:setOutSideClose(true)end function initList(a)a._platformListViewAdapter=ListViewWithBaseCellAdapter:new()a._platformListViewAdapter:regUI(a.lv_platformlist,RoyalCitySelectServerCell,76,10,2,255,0)a._serverListViewAdapter=ListViewWithBaseCellAdapter:new()a._serverListViewAdapter:regUI(a.lv_serverlist,RoyalCitySelectServerCell,76,10,2,255,0)end function refreshPlatformListview(a,b)local c,d=a:getPlatformList(b)a._platformListViewAdapter:resetData(c)if#c>0 then a._platformListViewAdapter:selectedIndex(d)end end function refreshServerListview(a)a._serverListViewAdapter:resetData(a:getSeverList())end function getPlatformList(a,b)local c={}local d=1 for e,f in pairs(a.proxy.platform or{})do if f~="IOS"then local h=function(e2)a.serverList=a.proxy:getServerNameList(e2)if not a.serverList then a.serverList={}a:getSeverNameListByPid(e2,function()if not a._isDisposed then a:refreshServerListview()end end)else a:refreshServerListview()end end table.insert(c,{server_id=e,server_name=f,cbfun=h})if b==e then d=#c end end end return c,d end function getSeverList(a)local list=a.serverList or{}for _,b in ipairs(list)do b["cbfun"]=function(c,d)sendNotification(RoyalCityConst.NOTE_SEND_SELECTSERVER,{server_id=c,server_name=d})g.moduleManager.close(g.panelNameConst.royalCitySelectAndServerPanel)end end return list end function getSeverNameListByPid(a,b,c)a.proxy:getServerList(b,function()a.serverList=a.proxy:getServerNameList(b)or{}if c then c()end end)end function getName(a)return g.panelNameConst.royalCitySelectAndServerPanel end function dispose(a)a.proxy=nil super.dispose(a)end end)
