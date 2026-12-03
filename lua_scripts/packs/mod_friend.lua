local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/friend/EnFriendProxy",function(...) module(...,seeall("lib.Class"),_PS)
FriendProxy=_RM"friend.FriendProxy"
_ins=nil
_B(_M,"ins",951)
function ctor(a)a.proxy=FriendProxy:ins()a:getReceiveEnergyData()end
function getReceiveEnergyData(a)
local b=function()
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_16)then
a:getReceiveEnergyList()
end
end
a.proxy:checkDataAvialable(b)
end
function getRequestFriendList(a)
local b=function(b)a.proxy:mainMenuShowRedPoint()end
a.proxy:getRequestFriendList(b,true)
end
function getReceiveEnergyList(a)
local b=function(b)a:getRequestFriendList()end
a.proxy:getReceiveEnergyList(b,true)
end
function testAtk(a,b,c,d)a.proxy:testAtk(b,c,d)end
function requestFriend(a,b,c)a.proxy:requestFriend(b,c)end end)
_R("game/modules/friend/FriendMessagePanel",function(...) module(...,_SU"BasePanel",_PS)proxy=nil
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=require("game.modules.friend.FriendProxy"):ins()
a.uid=c.uid
a.proxy:checkDataAvialable(function(...)a:initlayout()end)
end
function initlayout(a)Logger.showFatal("-----》》》 用邮件的")end
function createTabEvent(a)
local b={}
b["Button_send"]=function(...)a:sendMsg()end
b["Button_massageClose"]=function(...)a:close()end
return b
end
function sendMsg(a)
local b=a.TextField_massage:getStringValue()
if b==""then g.alertSuspend:showAlert(lang("friend_15"))return end
a.proxy:sendMsg(a.uid,b)
end
_B(_M,"dispose",1662)
function getName(a)return g.panelNameConst.friendMessagePanel end end)
_R("game/modules/friend/FriendMorePanel",function(...) module(...,_SU"BasePanel",_PS)
FriendProxy=_RM"friend.FriendProxy"
FormationProxy=_RM"formation.FormationProxy"
NOTE_USERHEAD="note_friendMore_userHead"
HeadIcon=_RU"headIcon.headIcon"
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
_B(_M,"ctor",6694)
function initlayout(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_friend_info")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_guildName=a.panel:getUIByName("Label_gongHui")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_fcV=a.panel:getUIByName("Label_zhanDouLi")
a.Image_icon=a.panel:getUIByName("Image_icon")
a.label_level=a.panel:getUIByName("Label_level")
a.label_title=a.panel:getUIByName("Label_title")
a.Panel_num=a.panel:getUIByName("Panel_num")
a.Button_arrangement=a.panel:getUIByName("Button_arrangement")
a.Button_chat=a.panel:getUIByName("Button_chat")
a.Button_delete=a.panel:getUIByName("Button_delete")
a.Button_add=a.panel:getUIByName("Button_add")
a.Button_blacklist=a.panel:getUIByName("Button_blacklist")
a.Button_pk=a.panel:getUIByName("Button_pk")
a.Button_mail=a.panel:getUIByName("Button_mail")
a.Button_collection=a.panel:getUIByName("Button_collection")
a.Button_arrangement:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_chat:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_delete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_blacklist:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_pk:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_mail:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_add:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_collection:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.label_title,ccc3(0x2d,0x1a,0x08))
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a.Panel_num:addChild(a.vipNumber)
a.vipNumber:setAnchorPoint(ccp(0,0))
a:run()
end
function run(a)
a.Label_guildName:setText(a.friendData["guild_name"]or lang("friend_3"))
if a.friendData.quality==nil or a.friendData.quality==0 then a.friendData.quality=1 end
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.friendData.quality)))
a.Label_name:setText(a.friendData["uname"])
a.Label_fcV:setText(a.friendData["fight_force"]or lang("friend_16"))
a.label_level:setText(string.format("LV.%s",a.friendData["level"]))
a.vipNumber:setText(a.friendData["vip"]or 0)
if not a.isFriendOpen then
a.Button_add:setVisible(not a.isFriendOpen)
a.Button_delete:setVisible(a.isFriendOpen)
return
end
a:addNoter()
a:setUserHead()
if a._panelType and a._panelType=="all_platform"then
a.Button_add:setVisible(false)
a.Button_delete:setVisible(false)
a.Button_mail:setVisible(false)
a.Button_chat:setVisible(false)
a.Button_blacklist:setVisible(false)
a.panel:getUIByName("Label_times"):setVisible(true)
a.panel:getUIByName("Label_times"):setText(a.friendData.worldPkNum)
local b,c=a.Button_pk:getPosition()
a.Button_pk:setPositionY(c+86)
else
a.panel:getUIByName("Label_times"):setVisible(false)
a.Button_add:setVisible(not a.isFriend)
a.Button_delete:setVisible(a.isFriend)
end
end
_B(_M,"addNoter",2,"removeNoter",2,"setUserHead",6106,"addUserHead",4297,"createTabEvent",8189,"createTabSound",6663)
function collection(a)
local b,c,d=a.friendData["server_id"],a.friendData["pid"],a.friendData["uid"]
g.network:sendMsg(g.netConst.CS_COLLECTION_GET_OTHER_INFO,function(b,c)
g.moduleManager.open(g.panelNameConst.collectionMainOtherPanel,{data=b,friendData=a.friendData})
end,{d})
end
_B(_M,"_openFormation",7359)
function friendAtk(a)
if a._panelType and a._panelType=="all_platform"then
a.proxy:onTestAllPlatformPk(a.friendData.server_id,a.friendData.pid,a.friendData,function()
a.friendData.worldPkNum=a.friendData.worldPkNum-1
a.panel:getUIByName("Label_times"):setText(a.friendData.worldPkNum)
end)
else
a.proxy:testAtk(g.mainData.userdata["uid"],a.friendData["uid"],a.friendData)
end
end
_B(_M,"addBlackList",7228,"breakOff",7444,"dispose",2529,"getName",405) end)
_R("game/modules/friend/FriendPanel",function(...) module(...,_SU"BasePanel",_PS)
proxy=nil
TabButtonList=_RU"TabButtonList"
FriendItem=_RM"friend.item.FriendItem"
FriendEnergyItem=_RM"friend.item.FriendEnergyItem"
FriendRequestItem=_RM"friend.item.FriendRequestItem"
FriendBlackListItem=_RM"friend.item.FriendBlackListItem"
FriendFaceBookItem=_RM"friend.item.FriendFaceBookItem"
FriendProxy=_RM"friend.FriendProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TAB_FRIEND_INDEX=1
TAB_GET_ENERGY_INDEX=2
TAB_REQUEST_INDEX=3
TAB_BLACKLIST_INDEX=4
TAB_FACEBOOKINVITED_INDEX=5
function ctor(a,b)
super.ctor(a,b)
a.listItemTab={}
a.itemList=nil
a.curTabIndex=0
a.proxy=FriendProxy:ins()
a.proxy:checkDataAvialable(function(...)a:init()end)
a:addNoter()
end
function init(a)
g.stat.sendStat(g.pointConst.POINT_FRIEND)
local b=function(b)a:initlayout()end
a.proxy:getReceiveEnergyList(b,true)
end
function addNoter(a)
regNotification(g.noteConst.FRIEND_SHOW_RED_POINT,a.showRedPoint,a)
regNotification(g.noteConst.FRIEND_REQUESTED_ADD,a.showRedPoint2,a)
regNotification(g.noteConst.FRIEND_FACEBOOK_INVITE,a.showFBRedPoint,a)
end
function removeNoter(a)
removeNotification(g.noteConst.FRIEND_REQUESTED_ADD,a)
removeNotification(g.noteConst.FRIEND_SHOW_RED_POINT,a)
removeNotification(g.noteConst.FRIEND_FACEBOOK_INVITE,a)
end
function initlayout(a)
a:panelReady()
a.panel=g.baseJsonUI:new("UI_friend_bg")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Button_friend=a.panel:getUIByName("Button_friend")
a.Button_getEnergy=a.panel:getUIByName("Button_getEnergy")
a.Button_request=a.panel:getUIByName("Button_require")
a.Button_blackList=a.panel:getUIByName("Button_blacklist")
a.Button_faceBook=a.panel:getUIByName("Button_FB")
a.Button_faceBook:setVisible(false)
a.Image_redPoint=a.panel:getUIByName("Image_redPoint")
a.Image_redPoint2=a.panel:getUIByName("Image_redPoint2")
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.invited_redPoint=ImageView:create()
a.invited_redPoint:setAnchorPoint(CCPoint(0.5,0.5))
a.invited_redPoint:loadTexture(b)
a.invited_redPoint:setPosition(ccp(68,-15))
a.Button_faceBook:addChild(a.invited_redPoint)
a.Button_friend:setTitleText(lang("friend_21"))
a.Button_getEnergy:setTitleText(lang("friend_22"))
a.Button_request:setTitleText(lang("friend_23"))
a.Button_blackList:setTitleText(lang("friend_24"))
a.Button_faceBook:setTitleText(lang("translate_785"))
a.tabsEvent=a:tabsTabEvent()
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
c[a.Button_friend]=function()a:tabsHandler(TAB_FRIEND_INDEX)end
c[a.Button_getEnergy]=function()a:tabsHandler(TAB_GET_ENERGY_INDEX)end
c[a.Button_request]=function()a:tabsHandler(TAB_REQUEST_INDEX)end
c[a.Button_blackList]=function()a:tabsHandler(TAB_BLACKLIST_INDEX)end
c[a.Button_faceBook]=function()a:tabsHandler(TAB_FACEBOOKINVITED_INDEX)end
local d={}
d[a.Button_friend]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
d[a.Button_getEnergy]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
d[a.Button_request]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
d[a.Button_blackList]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
d[a.Button_faceBook]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(d)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.Button_friend)
a:tabsHandler(TAB_FRIEND_INDEX)
a.curTabIndex=TAB_FRIEND_INDEX
a:initResources()
a:showRedPoint()
a:showRedPoint2()
a:showFBRedPoint()
end
function initResources(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.ENERGY,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ListItem,120,3,1,120,0)
end
function tabsHandler(a,b)
a.listItemTab={}
a.curTabIndex=b
a:removeItem()
a.tabsEvent[b]()
end
function tabsTabEvent(a)
local b={}
b[TAB_FRIEND_INDEX]=function(...)a:setFriendList()end
b[TAB_GET_ENERGY_INDEX]=function(...)a:setEnergyList()end
b[TAB_REQUEST_INDEX]=function(...)a:setRequestFriendList()end
b[TAB_BLACKLIST_INDEX]=function(...)a:setBlackList()end
b[TAB_FACEBOOKINVITED_INDEX]=function(...)a:setFaceBook()end
return b
end
function setFriendList(a)
a.itemList=FriendItem:new()
a.itemList:setPosition(CCPoint(87,71))
a:addWidget(a.itemList)
end
function setEnergyList(a)
a.itemList=FriendEnergyItem:new()
a.itemList:setCbFn(function()
a.tabButtons:setDefaultSelect(a.Button_friend)
a:tabsHandler(TAB_FRIEND_INDEX)
end)
a.itemList:setRedPoint(a.Image_redPoint)
a.itemList:setPosition(CCPoint(87,71))
a:addWidget(a.itemList)
end
function setRequestFriendList(a)
a.itemList=FriendRequestItem:new()
a.itemList:setRedPoint(a.Image_redPoint2)
a.itemList:setPosition(CCPoint(87,71))
a:addWidget(a.itemList)
end
function setBlackList(a)
a.itemList=FriendBlackListItem:new()
a.itemList:setPosition(CCPoint(87,71))
a:addWidget(a.itemList)
end
function setFaceBook(a)
a.itemList=FriendFaceBookItem:new()
a.itemList:setPosition(CCPoint(87,71))
a:addWidget(a.itemList)
end
function removeItem(a)
if a.itemList then
a.itemList:dispose()
a.itemList:removeFromParentAndCleanup(true)
a.itemList=nil
end
end
function showRedPoint(a)local b=a.proxy:showRedPoint()a.Image_redPoint:setVisible(b)end
function showRedPoint2(a)
if a.curTabIndex==TAB_REQUEST_INDEX then
a:tabsHandler(TAB_REQUEST_INDEX)
end
local b=a.proxy:showRedPoint2()
a.Image_redPoint2:setVisible(b)
end
function showFBRedPoint(a)local b=a.proxy:showFBRedPoint()a.invited_redPoint:setVisible(b)end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)a.proxy:mainMenuShowRedPoint()a:close()end
return b
end
_B(_M,"createTabSound",1920)
function getName(a)return g.panelNameConst.friendPanel end
function backPanel(a)
a._resourcesUI:backShow()
a:panelReady()
super.backPanel(a)
end
function dispose(a)
a:removeNoter()
a:removeItem()
a._resourcesUI:dispose()
a.proxy=nil
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/friend/FriendProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",5691,"initRelationTipsTab",7677,"getFriendData",669,"getFriendDataByUid",3620,"getBlackList",668,"todayReceiveTimes",670,"addFriend",6120,"onAddFriend",7520,"addBlack",4802,"onAddBlack",7112,"getRequestFriendList",4897,"onGetRequestFriendList",2887,"refuseAllFriend",4311,"onRefuseAllFriend",1531,"getRecommendFriendList",4310,"onGetRecommendFriendList",1531,"delFriend",4804,"onDelFriend",3285,"requestFriend",7344,"onRequestFriend",4679,"refuseFriend",4805,"onRefuseFriend",1862,"delBlack",4803,"onDelBlack",4588,"sendMsg",4817,"onSendMsg",3136,"requestFriendByName",4818,"onRequestFriendByName",6411)
function getReceiveEnergyList(a,b,c)local d=function(c,d)a:getReceiveEnergyListHandler(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_GET_RECEIVE_ENERGY_LIST,d,{g.mainData.userdata.uid},c)end
_B(_M,"getReceiveEnergyListHandler",2698,"presentEnergy",4966,"onPresentEnergy",5347,"_seqPresentEnergyForList",6958)
function presentEnergyForList(a,b,c)if not b or#b==0 then if c then c()end return end local d=g.databaseManager.currentConfigReader:getRawConfig()local e=(d and d.quick_send_energy_condition)or{30,2}if g.mainData.userdata.level<e[1]and g.mainData.userdata.vip<e[2]then a:_seqPresentEnergyForList(b,c)return end local f=function(d,e)a:onPresentEnergyForList(d,e,c,b)end g.network:sendMsg(g.netConst.CS_FRIEND_PRESENT_ENERGY_FOR_LIST,f,{b})end
_B(_M,"onPresentEnergyForList",4680,"receiveEnergy",5085)
function onReceiveEnergy(a,b,c,d,e)local f,h=a:getEnergyListDataByUid(e.uid)table.remove(a.energyListData,h)g.mainData.friendData.todayReceiveTimes=a:todayReceiveTimes()+1 local i=g.databaseManager.currentConfigReader:getEnergyGiftNum()g.mainData.userdata:addEnergy(i)if b and d then d()end sendNotification(g.netConst.CS_FRIEND_RECEIVE_ENERGY,e)end
_B(_M,"oneKeyReceiveAndPresent",4819)
function oneKeyReceiveAndPresentHandler(a,b,c,d)if type(b)~="table"then return end local e={}for f,h in ipairs(b)do local i,j=a:getEnergyListDataByUid(h)table.insert(e,i)table.remove(a.energyListData,j)end g.mainData.friendData:addTodayPresentUids(b)g.mainData.userdata:addEnergy(a.energyGiftNum*#b)g.mainData.friendData.todayReceiveTimes=a:todayReceiveTimes()+#b if d then d(e)end end
_B(_M,"getEnergyListDataByUid",3394)
function testAtk(a,b,c,d)local e=function(b,c)a:onTestAtk(b,c,d)end g.network:sendMsg(g.netConst.CS_FRIEND_USER_ATK,e,{b,c})end
_B(_M,"onTestAtk",7255)
function onTestAllPlatformPk(a,b,c,d,e)local f=g.mainData.userdata.currentConfig.top_fighting_times local h=function(b,c)if b.useNum then g.alertSuspend:showAlert(lang"translate_2211")else a:onTestAtk(b.fightRecord,c,d)if e then e()end end end g.network:sendMsg(g.netConst.CS_ALLPLATFORM_RANK_FIGHT,h,{b,c})end
_B(_M,"_onTestAllPlatformPkCB",103,"essentialData",680)
function showFBRedPoint(a)local b=g.mainData.actShareInviteData:getInviteRpState()return b end
function mainMenuShowRedPoint(a)local b=false if a:showRedPoint2()or a:showRedPoint()or a:showFBRedPoint()then b=true end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HAOYOU,isShow=b})end
_B(_M,"getFriendEnergyLimit",884,"friendLimit",893)
function getInvitedFaceBookDB(a)return g.mainData.actShareInviteData:getInvitedFaceBookDB()end
function getInvitedFaceBookList(a)local b=g.mainData.configData:getConfig"invitedIdList"if not g.timeUtil:checkTimeIsToday(b.time)then b.time=g.timeManager:getServerTime()b.idList={}g.mainData.configData:setConfig("invitedIdList",b)end return b.idList end
function getIsReceiveInvited(a,b)return g.mainData.actShareInviteData:getInviteStateByInviteId(b)end
function receiveInvitedReward(a,b,c)local d=function(d,e)a:onGetInvitedReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_SHAREINVITE_INVITE_RECEIVE,d,{b})end
function onGetInvitedReward(a,b,c,d,e)g.mainData.actShareInviteData:setInviteStateByInviteId(d)if e then e()end end
function invited(a,b,c)local d=function(d,e)a:onInvited(d,e,b,c)end g.invitedManager:invited(b,d)end
function onInvited(a,b,c,d,e)if b.errornu~="0"then return end local f=b.users local h=g.mainData.configData:getConfig"invitedIdList"if not g.timeUtil:checkTimeIsToday(h.time)then h.time=g.timeManager:getServerTime()h.idList={}end local i=true for j,k in pairs(f)do i=true for l,m in ipairs(h.idList)do if m==k then i=false end end if i then table.insert(h.idList,k)end end g.mainData.configData:setConfig("invitedIdList",h)if e then e()end end
if not _patchedRecheck5FriendProxyV1 then _patchedRecheck5FriendProxyV1=true function checkIsGetNumFull(a)local b=tonumber(a:getFriendEnergyLimit())or 0 local c=tonumber(a:todayReceiveTimes())or 0 return c>=b end function showRedPoint(a)if a:checkIsGetNumFull()then return false end return type(a.energyListData)=="table"and#a.energyListData>0 end function showRedPoint2(a)local b=(g and g.mainData_TM and string.find(_NAME or"","game_TM",1,true))and(g.mainData_TM.friendData or g.mainData.friendData)or(g and g.mainData and g.mainData.friendData)local c=b and b.requestFriendData return type(c)=="table"and#c>0 end end end)
_R("game/modules/friend/FriendRecommendItem",function(...) module(...,_SU"BasePanel",_PS)FriendProxy=_RM"friend.FriendProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FriendRecommendCell=_RM"friend.cell.FriendRecommendCell"
function ctor(a)super.ctor(a)a.proxy=FriendProxy:ins()a.timeId=-1 a:initLayout()a:initListView()a:setOutSideClose(true)a:addNoter()local b=a:getResetTime()if a.proxy.recommendFriendList==nil or#a.proxy.recommendFriendList==0 then local c=function(b)a.proxy.recommendFriendList=b a:sort(a.proxy.recommendFriendList)a._listViewAdapter:resetData(a.proxy.recommendFriendList)a:setButtonTime()a:_startMotion()end a.proxy:getRecommendFriendList(c)return end a:setButtonTime()a:sort(a.proxy.recommendFriendList)a._listViewAdapter:resetData(a.proxy.recommendFriendList)end
function sort(a,b)table.sort(b,function(a,b)if a.status~=b.status then return a.status<b.status end if a.logoff_time~=b.logoff_time then return a.logoff_time>b.logoff_time end end)end
function _startMotion(a)if a._listViewAdapter then a._listViewAdapter:setTouchMovedEnabled(true)end end
function addNoter(a)regNotification(g.netConst.CS_FRIEND_REQUESTFRIEND,a.removeFriendHandler,a)end
function removeNoter(a)removeNotification(g.netConst.CS_FRIEND_REQUESTFRIEND,a)end
function removeFriendHandler(a,b)local c=b.data a._listViewAdapter:removeDataAt(c)end
function resetlist(a)local b=function(b)a.proxy.lastResetTimeStamp=g.timeManager:getServerTime()a.proxy.recommendFriendList=b a:sort(a.proxy.recommendFriendList)a._listViewAdapter:resetData(a.proxy.recommendFriendList)a:setButtonTime()a:_startMotion()AudioEngine.playEffectByID(g.soundConst.SOUND_CHANGE_PAGE_BTN)end a.proxy:getRecommendFriendList(b)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_friend_recommend"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.button_refresh=a.panel:getUIByName"Button_refresh"a.listView_info=a.panel:getUIByName"ListView_info"a.button_refresh:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)end
function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_info,FriendRecommendCell,150,5,2,460,0)end
function createTabEvent(a)local b={}b.Button_refresh=function()a:resetlist()end return b end
function createTabSound(a)local b={}b.Button_refresh=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function setButtonTime(a)a:onTimerComplete()end
function addTime(a,b)a.interval=b a:closeTime()a.timeId=g.timerManager:addTimer(1,function()a:onTimer()end,function()a:onTimerComplete()end,b)a.button_refresh:setTitleText(string.format(lang"friend_43",a.interval))end
function onTimer(a)a.interval=a.interval-1 a.button_refresh:setTitleText(string.format(lang"friend_43",a.interval))end
function onTimerComplete(a)a.button_refresh:setTitleText(lang"friend_44")a.button_refresh:setTouchEnabled(true)g.util:shader(a.button_refresh,0)end
_B(_M,"closeTime",3698)
function getResetTime(a)local b local c=g.timeManager:getServerTime()b=a.proxy.lastResetTimeStamp+a.proxy.resetTime-c return b end
function getName(a)return g.panelNameConst.friendRecommendItem end
function dispose(a)a:removeNoter()a:closeTime()a.panel=nil a._listViewAdapter:dispose()a._listViewAdapter=nil super.dispose(a)end end)
_R("game/modules/friend/FriendSeekPanel",function(...) module(...,_SU"BasePanel",_PS)
FriendProxy=_RM"friend.FriendProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=FriendProxy:ins()
a.item=nil
a.preName=nil
a.palyerData={}
a.proxy:checkDataAvialable(function(...)a:initlayout()end)
a:addNoter()
a:setOutSideClose(true)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_friend_find")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_cancel=a.panel:getUIByName("Button_cancel")
a.button_add=a.panel:getUIByName("Button_add")
a.button_add:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.button_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:initInput()
end
function initInput(a)
local b=CCSizeMake(332,50)
local c=CCSizeMake(b.width,b.height)
local d=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a.inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))
a.inputBox:setPosition(ccp(585,319))
a.inputBox:setPlaceHolder(lang("friend_45"))
a.inputBox:setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))
a.inputBox:setFontSize(24)
a.inputBox:setFontColor(ccc3(0xff,0xff,0xff))
a.inputBox:setMaxLength(15)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(-128)
a:addChild(a.inputBox)
end
function createTabEvent(a)
local b={}
b["Button_cancel"]=function(...)a:close()end
b["Button_add"]=function(...)a:seekFriend()end
return b
end
function createTabSound(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function seekFriend(a)
if g.mainData.userdata.search_name_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a.inputBox:getText()
if b==nil or b==""then
g.alertSuspend:showAlert(lang("friend_46"))
else
local c,d=string.gsub(b," "," ")
if d>0 then g.alertSuspend:showAlert(string.format(lang("friend_47"),d))return end
if b==g.mainData.userdata.uname then
g.alertSuspend:showAlert(lang("friend_48"))
return
end
local e=g.stringUtil.utfStrLen(b)
if e>15 then
g.alertSuspend:showAlert(lang("friend_49"))
return
end
local f=function()a:close()end
a.preName=b
a.proxy:requestFriendByName(b,f)
end
end
function dispose(a)
a.proxy=nil
a.panel=nil
a:removeNoter()
super.dispose(a)
end
function getName(a)return g.panelNameConst.friendSeekPanel end end)
_R("game/modules/friend/cell/FriendBlackListCell",function(...) module(...,_SM"friend.cell.FriendCell",_PS)
_B(_M,"ctor",223)
function initLayout(a)
super.initLayout(a)
a.button_give:setTitleText(lang("friend_1"))
a.button_give:setVisible(true)
a.button_give2:setVisible(false)
end
function onClickButton(a)a.proxy:delBlack(a.data)end
_B(_M,"presentStatus",2,"dispose",224) end)
_R("game/modules/friend/cell/FriendCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FriendProxy=_RM"friend.FriendProxy"
NOTE_USERHEAD="friend_friendUserHead"
function ctor(a)
a.proxy=FriendProxy:ins()
super.ctor(a)
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_friend_friendCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.button_give=a.panel:getUIByName("Button_give")
a.button_give2=a.panel:getUIByName("Button_give2")
a.button_give2:setVisible(true)
a.button_give:setVisible(false)
a.image_iconBg=a.panel:getUIByName("Image_iconBg")
a.label_level=a.panel:getUIByName("Label_level")
a.label_fight=a.panel:getUIByName("Label_ZhanDouLiNum")
a.label_guildName=a.panel:getUIByName("Label_gongHuiName")
a.label_online=a.panel:getUIByName("Label_online")
a.button_give:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a.button_give2:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a:addChild(a.vipNumber)
a.vipNumber:setAnchorPoint(ccp(0,0))
a.vipNumber:setPosition(CCPoint(65,20))
a:initIcon()
end
_B(_M,"initIcon",6202)
function createTabEvent(a)
local b={}
b["Button_give"]=function()a:onClickButton()end
b["Button_give2"]=function()a:onClickButton2()end
b["Panel_click"]=function()g.moduleManager.open(g.panelNameConst.friendMorePanel,a.data)end
return b
end
function createTabSound(a)
local b={}
b["Button_give"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_give2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_click"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"onClickButton",2)
function onClickButton2(a)
a.proxy:presentEnergy({a.uid},function()if a.cbFun then a.cbFun()end a:presentStatus()
g.alertSuspend:showAlert(lang("friend_2"),0,2)end)
end
function setData(a,b)
a.data=b
a.uid=b.uid
a.pid=b.pid
a.uname=b.uname
a.status=b.status
a.logoff_time=b.logoff_time
a.level=b.level
a.utid=b.utid
a.vip=b.vip
a.fight_force=b.fight_force
a.guild_name=b.guild_name or lang("friend_3")
a.quality=b.quality
a.dress_id=b.dress_id
a.avatar_id=b.avatar_id
if a.quality==0 then a.quality=1 end
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.quality)))
a.label_name:setText(a.uname)
a.cbFun=b.fun
a.label_fight:setText(a.fight_force)
a.label_level:setText(string.format("%s",a.level))
a.vipNumber:setText(a.vip)
a.label_guildName:setText(a.guild_name)
a:friendStatus()
a:setUserHead()
a:presentStatus()
end
function presentStatus(a)
if g.mainData.friendData:checkTodayIsPresentByUid(a.uid)then
a.icon:setVisible(true)
a.button_give2:setVisible(false)
else
a.button_give2:setVisible(true)
a.icon:setVisible(false)
end
end
function friendStatus(a)
if a.status==1 then
a.label_online:setColor(ccc3(0x42,0xcd,0x46))
a.label_online:setText(lang("friend_4"))
else
a.label_online:setColor(ccc3(0x8d,0x8d,0x8d))
local b=g.timeManager:getServerTime()-a.logoff_time
a.label_online:setText(g.timeUtil:getFormatPassTime(b))
end
end
function setUserHead(a)
a.note_headIcon=NOTE_USERHEAD..a.uid
a:addNoter()
local b=g.userHeadManager:getUserHead(a.pid,nil,100,100,a.utid,a.note_headIcon,a.quality,a.dress_id)
a:addHead(b)
a.useravatarbox=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,a.avatar_id,nil,g.priceTypeConst.TYPE_4)
a.image_iconBg:addChild(a.useravatarbox)
a.useravatarbox:setPosition(ccp(50,50))
if a.useravatarbox then
a.useravatarbox:setHeadFrameId(a.avatar_id,100)
end
end
function addNoter(a)
if a.note_headIcon and hasNotification(a.note_headIcon,a)==false then regNotification(a.note_headIcon,a.addHeadHandler,a)end
end
function removeNoter(a)
if a.note_headIcon and hasNotification(a.note_headIcon,a)then removeNotification(a.note_headIcon,a)end
a.note_headIcon=nil
end
_B(_M,"addHeadHandler",940)
function addHead(a,b)
a:removeUserHead()
a.userImage=b
if b and a.image_iconBg then
a.userImage:setAnchorPoint(CCPoint(0,0))
a.image_iconBg:addNode(a.userImage)
end
end
_B(_M,"removeUserHead",2259)
function clearData(a)
a:removeNoter()
a:clearUi()
super.clearData(a)
end
function clearUi(a)if a.useravatarbox then a.useravatarbox:dispose()end a:removeUserHead()end
function dispose(a)
a:clearUi()
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/friend/cell/FriendEmptyCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"ctor",3018)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_emptyBag_Cell2")
a.img_icon=a.panel:getUIByName("Image_goBg")
a.lb_info=a.panel:getUIByName("Label_label")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
a:setData()
end
function selected(a,b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif c==TOUCH_EVENT_ENDED then
if a.cbfn then a.cbfn()end
end
end
function setData(a)
a.btn=a.data["btn"]
a.lb_info:setText(a.btn)
a.cbfn=a.data["cbfn"]
end
_B(_M,"dispose",141) end)
_R("game/modules/friend/cell/FriendEnergyCell",function(...) module(...,_SM"friend.cell.FriendCell",_PS)
_B(_M,"ctor",223)
function initLayout(a)
super.initLayout(a)
a.button_give:setTitleText(lang("friend_5"))
a.button_give:setVisible(true)
a.button_give2:setVisible(false)
end
function onClickButton(a)a:getEnergy()end
function getEnergy(a)
if a:checkIsGet()then
local b=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)
g.alertSuspend:showAlert(lang("friend_6"))end
a.proxy:receiveEnergy(a.data,b)
else
g.alertSuspend:showAlert(lang("friend_7"))
end
end
function checkIsGet(a)
local b=a.proxy:getFriendEnergyLimit()
local c=a.proxy:todayReceiveTimes()
if c>=b then
return false
end
return true
end
_B(_M,"presentStatus",2,"dispose",224) end)
_R("game/modules/friend/cell/FriendRecommendCell",function(...) module(...,_SM"friend.cell.FriendCell",_PS)
_B(_M,"ctor",223)
function initLayout(a)
super.initLayout(a)
a.button_give:setTitleText(lang("friend_8"))
a.button_give:setVisible(true)
a.button_give2:setVisible(false)
end
function onClickButton(a)a:recommend()end
function recommend(a)
local b=function()
a.data["isRequest"]=true
sendNotification(g.netConst.CS_FRIEND_REQUESTFRIEND,a.index)
end
a.proxy:requestFriend(a.data["uid"],b)
end
_B(_M,"presentStatus",2)
function setData(a,b,c)super.setData(a,b,c)a.index=c end
function setBtnState(a)
if a.data["isRequest"]then
g.util:shader(a.button_give,1)
a.button_give:setTouchEnabled(false)
else
g.util:shader(a.button_give,0)
a.button_give:setTouchEnabled(true)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/friend/cell/FriendRequestCell",function(...) module(...,_SM"friend.cell.FriendCell",_PS)
_B(_M,"ctor",223)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_friend_requstCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.label_fight=a.panel:getUIByName("Label_ZhanDouLiNum")
a.label_guildName=a.panel:getUIByName("Label_gongHuiName")
a.label_level=a.panel:getUIByName("Label_level")
a.image_iconBg=a.panel:getUIByName("Image_iconBg")
a.Button_agree=a.panel:getUIByName("Button_agree")
a.Button_fefuse=a.panel:getUIByName("Button_fefuse")
a.Button_fefuse:setTitleColor(ccc3(0xec,0xd7,0xb7))
a.Button_agree:setTitleColor(ccc3(0xec,0xd7,0xb7))
a.Button_fefuse:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a.Button_agree:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a:addChild(a.vipNumber)
a.vipNumber:setAnchorPoint(ccp(0,0))
a.vipNumber:setPosition(CCPoint(65,20))
end
function createTabEvent(a)
local b={}
b["Button_agree"]=function()a.proxy:addFriend(a.data)end
b["Button_fefuse"]=function()a.proxy:refuseFriend(a.data)end
b["Panel_click"]=function()g.moduleManager.open(g.panelNameConst.friendMorePanel,a.data)end
return b
end
function createTabSound(a)
local b={}
b["Button_agree"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fefuse"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_click"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b)
a.data=b
a.uid=b.uid
a.pid=b.pid
a.uname=b.uname
a.status=b.status
a.level=b.level
a.utid=b.utid
a.fight_force=b.fight_force
a.guild_name=b.guild_name
a.request_time=b.request_time
a.vip=b.vip
a.dress_id=b.dress_id
a.avatar_id=b.avatar_id
a.label_fight:setText(a.fight_force)
a.label_level:setText(string.format("LV.%s",a.level))
a.quality=b.quality
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.quality)))
a.label_name:setText(a.uname)
a.vipNumber:setText(a.vip)
a.label_guildName:setText(a.guild_name or lang(friend_3))
a:setUserHead()
end
_B(_M,"dispose",224) end)
_R("game/modules/friend/item/FriendBlackListItem",function(...) module(...,_SU"BaseUI",_PS)
FriendProxy=_RM"friend.FriendProxy"
FriendBlackListCell=_RM"friend.cell.FriendBlackListCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
a.proxy=FriendProxy:ins()
a.listData=nil
a:initLayout()
a:initListView()
a:addNoter()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_friend_requstPanel")
a:addChild(a.panel)
a.listView_info=a.panel:getUIByName("ListView_info")
end
function addNoter(a)
regNotification(g.noteConst.FRIEND_DEL_BLACK_FRIEND,a.removeFriendHandler,a)
end
function removeNoter(a)removeNotification(g.noteConst.FRIEND_DEL_BLACK_FRIEND,a)end
function removeFriendHandler(a,b)
local c=b.data
if a._listViewAdapter then a._listViewAdapter:removeData(c)end
g.mainData.friendData:removeRequestFriend(c)
if a.redPoint and#g.mainData.friendData.requestFriendData==0 then
a.redPoint:setVisible(false)
end
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_info,FriendBlackListCell,150,3,2,460,10)
a.listData=a.proxy:getBlackList()
a._listViewAdapter:resetData(a.listData)
a:_startMotion()
end
_B(_M,"_startMotion",4419,"dispose",994,"createInstance",239) end)
_R("game/modules/friend/item/FriendEmptyPanel",function(...) module(...,_SU"BaseUI",_PS)
FriendEmptyCell=_RM"friend.cell.FriendEmptyCell"
_B(_M,"createInstance",239,"ctor",3018,"_initLayout",5789)
function setData(a)a.lb_info:setText(a.data["lb"])a:setGuide()end
function setGuide(a)
local b=0
local c=FriendEmptyCell:new({data=a.data})
a.panel_go:addChild(c)
c:setPositionY((a.panel_go:getSize().height-c:getSize().height)/2)
end
_B(_M,"dispose",964) end)
_R("game/modules/friend/item/FriendEnergyItem",function(...) module(...,_SM"friend.item.FriendItem",_PS)
FriendEnergyCell=_RM"friend.cell.FriendEnergyCell"
function ctor(a)
super.ctor(a)
local b=function(b)a:run(b)end
a.proxy:getReceiveEnergyList(b)
end
function run(a,b)
a.emptyData={btn=lang("friend_9"),lb=lang("friend_10"),cbfn=function()a.cbFn()end}
a.listData=b
a:emptyStatus(#b==0)
a._listViewAdapter:resetData(b)
a:setButtonStatus()
a:_startMotion()
end
function setCbFn(a,b)a.cbFn=b end
function addNoter(a)regNotification(g.netConst.CS_FRIEND_RECEIVE_ENERGY,a.resetlabel,a)end
function removeNoter(a)removeNotification(g.netConst.CS_FRIEND_RECEIVE_ENERGY,a)end
function resetlabel(a,b)
local c=b.data
a._listViewAdapter:removeData(c)
for d,e in ipairs(a.listData)do
if e["uid"]==c["uid"]then
table.remove(a.listData,d)
end
end
if#a.listData==0 and a.redPoint then
a.redPoint:setVisible(false)
end
a:setlabel()
a:setButtonStatus()
end
function setRedPoint(a,b)a.redPoint=b end
function initLayout(a)
super.initLayout(a)
a.normalBtnPnl:setVisible(false)
a.button_refuse:setVisible(false)
a.button_one:setVisible(true)
a.label_friendNum:setPosition(CCPoint(150,47))
a.label_num:setPosition(CCPoint(255,47))
a.label_friendNum:setText(lang("friend_11"))
a:setlabel()
end
_B(_M,"processConditionBtn",2)
function setlabel(a)
local b=a.proxy:getFriendEnergyLimit()
local c=a.proxy:todayReceiveTimes()
local d=b-c
if d<0 then d=0 end
a.label_num:setText(d)
end
function setButtonStatus(a)
local b=a:checkIsGetReward()
if b then
g.util:shader(a.button_one,0)
else
g.util:shader(a.button_one,1)
end
a.button_one:setTouchEnabled(b)
end
function checkIsGetReward(a)
local b=a.proxy:getFriendEnergyLimit()
local c=a.proxy:todayReceiveTimes()
if c>=b then
return false
end
if#a.listData==0 then
return false
end
return true
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_info,FriendEnergyCell,150,3,2,460,10)
end
function createTabEvent(a)
local b={}
b["Button_one"]=function(...)a:oneKeyReceiveAndPresent()end
return b
end
function oneKeyReceiveAndPresent(a)
local b={}
for c,d in pairs(a.listData)do
table.insert(b,d.uid)
end
local e=function(b)
for c,d in ipairs(b)do
a._listViewAdapter:removeData(d)
end
a:setlabel()
a:setButtonStatus()
if a.redPoint then a.redPoint:setVisible(false)end
AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)
g.alertSuspend:showAlert(lang("friend_6"))
end
a.proxy:oneKeyReceiveAndPresent(b,e)
end
_B(_M,"dispose",1271) end)
_R("game/modules/friend/item/FriendFaceBookItem",function(...) module(...,_SU"BaseUI",_PS)
FriendProxy=_RM"friend.FriendProxy"
function ctor(a)
a.proxy=FriendProxy:ins()
a.dbData=nil
a:initLayout()
a:initLihui()
a:addNoter()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_friend_FB")
a:addChild(a.panel)
a.spine_lihui=a.panel:getUIByName("Panel_1")
a.image_item=a.panel:getUIByName("Panel_2")
a.label_itemname=a.panel:getUIByName("Label_3")
a.button_invited=a.panel:getUIByName("Button_1")
a.label_invitednum=a.panel:getUIByName("Label_5")
a.label_facebook=a.panel:getUIByName("Label_7")
a.label_nowProgress=a.panel:getUIByName("Label_10")
a.image_receiveOver=a.panel:getUIByName("Image_1")
a.dbData=a.proxy:getInvitedFaceBookDB()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshPanel()
end
function initLihui(a)
local b=1138
a.spine=g.spineSpriteManager:getLihuiSprite(b)
a.spine_lihui:addChild(a.spine)
a.spine:setBgVisible(false)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
function createTabEvent(a)
local b={}
b["Button_1"]=function(...)a:invitedOrReceive()end
return b
end
_B(_M,"createTabSound",1912)
function invitedOrReceive(a)
if not a.dbData then return end
local b=a.proxy:getInvitedFaceBookList()
if not a.proxy:getIsReceiveInvited(a.dbData["id"])and#b>=tonumber(a.dbData["quantity"])then
local c=function(...)a:onReceiveCallback()end
a.proxy:receiveInvitedReward(a.dbData["id"],c)
else
local d=function(...)a:onInvitedCallback()end
a.proxy:invited(0,d)
end
end
_B(_M,"onInvitedCallback",160,"onReceiveCallback",160,"addNoter",2,"removeNoter",2)
function refreshPanel(a)
if not a.dbData then return end
local b=a.proxy:getInvitedFaceBookList()
if not a.item then
local c=a.dbData["reward"][1]
a.item=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.image_item:addChild(a.item)
local d=g.priceIconFactory:getPriceNameByTypeAndID(c[1],c[2])
local e=g.priceIconFactory:getPriceQualityByTypeAndID(c[1],c[2])
a.label_itemname:setText(d)
a.label_itemname:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e)))
end
a.label_invitednum:setText(tostring(a.dbData["quantity"]))
a.label_nowProgress:setText(#b.."/"..tostring(a.dbData["quantity"]))
a.image_receiveOver:setVisible(a.proxy:getIsReceiveInvited(a.dbData["id"]))
if not a.proxy:getIsReceiveInvited(a.dbData["id"])and#b>=tonumber(a.dbData["quantity"])then
a.button_invited:setTitleText(lang("ui_5"))
else
a.button_invited:setTitleText(lang("ui_1533"))
end
end
_B(_M,"clearSpine",4269)
function closeItems(a)
if a.item then
a.item:removeFromParentAndCleanup(true)
end
a.item=nil
end
function dispose(a)
a.proxy=nil
a.dbData=nil
a:closeItems()
a:clearSpine()
super.dispose(a)
end
_B(_M,"createInstance",239) end)
_R("game/modules/friend/item/FriendItem",function(...) module(...,_SU"BaseUI",_PS)FriendProxy=_RM"friend.FriendProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FriendCell=_RM"friend.cell.FriendCell"FriendEmptyPanel=_RM"friend.item.FriendEmptyPanel"EmptyTab={}EmptyTab.friend={btn=lang"friend_12",lb=lang"friend_13",cbfn=function()linkFn()end}
function ctor(a,b)super.ctor(a,b)a.proxy=FriendProxy:ins()a.emptyData=EmptyTab.friend a:initLayout()a:initListView()a:addNoter()end
function addNoter(a)regNotification(g.noteConst.FRIEND_RECOMMEND_FRIEND_LIST,a.addFriendHandler,a)regNotification(g.noteConst.FRIEND_ADD_FRIEND_TO_BLACK,a.removeFriendHandler,a)regNotification(g.noteConst.FRIEND_DEL_FRIEND,a.removeFriendHandler,a)regNotification(g.noteConst.FRIEND_CONSENT_FRIEND,a.addFriendHandler,a)regNotification(g.noteConst.FRIEND_REFUSE_FRIEND,a.removeFriendHandler,a)end
_B(_M,"removeNoter",5260)
function addFriendHandler(a,b)local c=b.data a._listViewAdapter:addData(c)a:setList()a:setFriendNumLabel()end
function removeFriendHandler(a,b)local c=b.data a._listViewAdapter:removeData(c)a:setFriendNumLabel()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_friend_friendPanel"a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.listView_info=a.panel:getUIByName"ListView_info"a.label_friendNum=a.panel:getUIByName"Label_friendNum"a.label_num=a.panel:getUIByName"Label_num"a.normalBtnPnl=a.panel:getUIByName"Panel_normalButtons"a.button_recommend=a.panel:getUIByName"Button_recommend"a.button_add=a.panel:getUIByName"Button_add"a.oneBtnPresent=a.panel:getUIByName"Button_oneButtonPresent"a.button_one=a.panel:getUIByName"Button_one"a.button_refuse=a.panel:getUIByName"Button_refuse"a.button_add:setTitleOffsetPosition(ccp(0,2))a.button_recommend:setTitleOffsetPosition(ccp(0,2))a.button_one:setTitleOffsetPosition(ccp(0,1))a.button_one:setVisible(false)a.button_refuse:setVisible(false)a.label_friendNum:setText(lang"friend_14")g.util.addLabelStroke(a.label_friendNum,ccc3(0,0,0))g.util.addLabelStroke(a.label_num,ccc3(0,0,0))a.button_one:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_add:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.oneBtnPresent:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_recommend:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_refuse:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:setFriendNumLabel()a:processConditionBtn()end
function processConditionBtn(a)local b=g.databaseManager.currentConfigReader:getRowById(1).quick_send_energy_condition local c=g.mainData.userdata if#a.proxy:getFriendData()~=0 then a.normalBtnPnl:setPosition(ccp(0,0))else a.oneBtnPresent:setVisible(false)a.normalBtnPnl:setPosition(ccp(182,0))end end
function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_info,FriendCell,150,3,2,460,10)a:setList()a:_startMotion()end
function setFriendNumLabel(a)local b=#a.proxy:getFriendData()a.label_num:setText(string.format("%s/%s",b,a.proxy:friendLimit()))end
function setList(a)a.listData=a.proxy:getFriendData()for b,c in pairs(a.listData)do if g.mainData.friendData:checkTodayIsPresentByUid(c.uid)then c.isPresent=1 else c.isPresent=0 end c.fun=function()a:setList()end end a:sort(a.listData)a:emptyStatus(#a.listData==0)a._listViewAdapter:resetData(a.listData)end
_B(_M,"_startMotion",605)
function createTabEvent(a)local b={}b.Button_add=function(...)g.moduleManager.open(g.panelNameConst.friendSeekPanel)end b.Button_recommend=function(...)g.moduleManager.open(g.panelNameConst.friendRecommendItem)end b.Button_oneButtonPresent=function(...)a:oneButtonPresentHandler()end return b end
function createTabSound(a)local b={}b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_recommend=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_oneButtonPresent=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_one=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function oneButtonPresentHandler(a)if a._isPresentingEnergy then return end local b={}for c,d in ipairs(a.listData)do if d.isPresent==1 then break end table.insert(b,d.uid)end local e=#b if e==0 then g.alertSuspend:showAlert(lang"translate_1370")else a._isPresentingEnergy=true local f=function(...)a._isPresentingEnergy=false a:setList()g.alertSuspend:showAlert(string.format(lang"translate_1371",e),0,2)end a.proxy:presentEnergyForList(b,f)end end
function sort(a,b)table.sort(b,function(a,b)if a.isPresent~=b.isPresent then return a.isPresent<b.isPresent end if a.status~=b.status then return a.status<b.status end if a.logoff_time~=b.logoff_time then return a.logoff_time>b.logoff_time end end)end
_B(_M,"linkFn",1054)
function emptyStatus(a,b)if b then if a._emptyPanel==nil then a._emptyPanel=FriendEmptyPanel:new{data=a.emptyData}a._emptyPanel:setPosition(ccp(35,120))a:addChild(a._emptyPanel)else a._emptyPanel:removeFromParentAndCleanup(true)a._emptyPanel=nil a:emptyStatus(b)end else if a._emptyPanel then a._emptyPanel:removeFromParentAndCleanup(true)a._emptyPanel=nil end end end
function dispose(a)a:removeNoter()a._listViewAdapter:dispose()a.panel=nil a.proxy=nil if a._emptyPanel then a._emptyPanel:removeFromParentAndCleanup(true)a._emptyPanel=nil end super.dispose(a)end
_B(_M,"createInstance",239) end)
_R("game/modules/friend/item/FriendRequestItem",function(...) module(...,_SM"friend.item.FriendItem",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FriendRequestCell=_RM"friend.cell.FriendRequestCell"
FriendProxy=_RM"friend.FriendProxy"
FriendEmptyPanel=_RM"friend.item.FriendEmptyPanel"
EmptyTab={}
EmptyTab["request"]={btn=lang("friend_12"),lb=lang("friend_13"),cbfn=function()linkFn()end}
function ctor(a)
super.ctor(a)
a.proxy=FriendProxy:ins()
a.listData={}
local b=function(b)
if tolua.isnull(a)then
return
end
a:run(b)
end
a.proxy:getRequestFriendList(b)
end
function run(a,b)
a.emptyData=EmptyTab["request"]
a.listData=b
a:emptyStatus(#a.listData==0)
a._listViewAdapter:resetData(a.listData)
a:_startMotion()
end
_B(_M,"_startMotion",4419)
function addNoter(a)
regNotification(g.noteConst.FRIEND_RECOMMEND_FRIEND_LIST,a.removeFriendHandler,a)
regNotification(g.noteConst.FRIEND_ADD_FRIEND_TO_BLACK,a.removeFriendHandler,a)
regNotification(g.noteConst.FRIEND_DEL_FRIEND,a.removeFriendHandler,a)
regNotification(g.noteConst.FRIEND_CONSENT_FRIEND,a.removeFriendHandler,a)
regNotification(g.noteConst.FRIEND_REFUSE_FRIEND,a.removeFriendHandler,a)
end
_B(_M,"removeNoter",5260)
function removeFriendHandler(a,b)
local c=b.data
a._listViewAdapter:removeData(c)
g.mainData.friendData:removeRequestFriend(c)
if a.redPoint and#g.mainData.friendData.requestFriendData==0 then
a.redPoint:setVisible(false)
end
a:emptyStatus(#a.listData==0)
end
function setRedPoint(a,b)a.redPoint=b end
function initLayout(a)
super.initLayout(a)
a.normalBtnPnl:setVisible(false)
a.button_one:setVisible(false)
a.button_refuse:setVisible(true)
a.label_num:setText(" ")
a.label_friendNum:setText(" ")
end
_B(_M,"processConditionBtn",2)
function createTabEvent(a)
local b={}
b["Button_refuse"]=function(...)
local b=function(b)
if a.refuseAllFriend then
a:refuseAllFriend(b)
a:emptyStatus(#a.listData==0)
end
end
a.proxy:refuseAllFriend(b)
end
return b
end
function refuseAllFriend(a,b)
if b["ret"]=="ok"then
for c,d in ipairs(b["refuse_uids"])do
a:removeCellByUid(d)
end
if a.redPoint and#g.mainData.friendData.requestFriendData==0 then
a.redPoint:setVisible(false)
end
end
end
function removeCellByUid(a,b)
for c,d in ipairs(a.listData or{})do
if d["uid"]==b then
a._listViewAdapter:removeData(d)
g.mainData.friendData:removeRequestFriend(d)
return
end
end
end
_B(_M,"createTabSound",1964,"setFriendNumLabel",2)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_info,FriendRequestCell,150,5,2,460,10)
end
_B(_M,"linkFn",1054)
function emptyStatus(a,b)
if b then
if a._emptyPanel==nil then
a._emptyPanel=FriendEmptyPanel:new({data=a.emptyData})
a._emptyPanel:setPosition(ccp(35,120))
a:addChild(a._emptyPanel)
else
a._emptyPanel:removeFromParentAndCleanup(true)
a._emptyPanel=nil
a:emptyStatus(b)
end
else
if a._emptyPanel then
a._emptyPanel:removeFromParentAndCleanup(true)
a._emptyPanel=nil
end
end
a:setButtonStatus(not b)
end
function setButtonStatus(a,b)
if b then
g.util:shader(a.button_refuse,0)
else
g.util:shader(a.button_refuse,1)
end
a.button_refuse:setTouchEnabled(b)
end
function dispose(a)
a.redPoint=nil
a.panel=nil
if a._emptyPanel then
a._emptyPanel:removeFromParentAndCleanup(true)
a._emptyPanel=nil
end
super.dispose(a)
end
_B(_M,"createInstance",239) end)
