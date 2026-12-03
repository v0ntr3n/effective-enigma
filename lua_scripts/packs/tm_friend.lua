local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/friend/FriendMorePanel",function(...) module(...,_SU"BasePanel",_PS)
FriendProxy=_RT"friend.FriendProxy"
FormationProxy=_RT"formation.FormationProxy"
NOTE_USERHEAD="note_friendMore_userHead"
HeadIcon=_RU"headIcon.headIcon"
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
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
a.Panel_num:setVisible(false)
a.Image_vip=a.panel:getUIByName("Image_vip")
a.Image_vip:setVisible(false)
a.Image_vipBg=a.panel:getUIByName("Image_vipBg")
a.Image_vipBg:setVisible(false)
a.Button_arrangement=a.panel:getUIByName("Button_arrangement")
if g.SDKUtil.getAppleReviewState()then a.Button_arrangement:setVisible(false)end
a.Button_chat=a.panel:getUIByName("Button_chat")
a.Button_delete=a.panel:getUIByName("Button_delete")
a.Button_add=a.panel:getUIByName("Button_add")
a.Button_blacklist=a.panel:getUIByName("Button_blacklist")
a.Button_pk=a.panel:getUIByName("Button_pk")
if g.SDKUtil.getAppleReviewState()then a.Button_pk:setVisible(false)end
a.Button_mail=a.panel:getUIByName("Button_mail")
a.Button_collection=a.panel:getUIByName("Button_collection")
a.Button_chat:setVisible(false)
a.Button_delete:setVisible(false)
a.Button_add:setVisible(false)
a.Button_blacklist:setVisible(false)
a.Button_mail:setVisible(false)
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
a.Button_add:setVisible(false)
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
a.panel:getUIByName("Label_times"):setVisible(false)
a.panel:getUIByName("Label_times"):setText(a.friendData.worldPkNum)
local b,c=a.Button_pk:getPosition()
a.Button_pk:setPositionY(c+86)
else
a.panel:getUIByName("Label_times"):setVisible(false)
a.Button_add:setVisible(false)
a.Button_delete:setVisible(a.isFriend)
end
end
_B(_M,"addNoter",2,"removeNoter",2,"setUserHead",6106,"addUserHead",4297,"createTabEvent",8189,"createTabSound",6663)
function collection(a)
if a._panelType and a._panelType=="all_platform"then
local b,c,d=a.friendData["server_id"],a.friendData["pid"],a.friendData["uid"]
g.network:sendMsg(g.netConst_TM.CS_RANKLIST_COLLECT_INFO,function(b,c)
g.moduleManager.open(g.panelNameConst_TM.collectionMainOtherPanel,{data=b,friendData=a.friendData})
end,{b,c})
end
end
_B(_M,"_openFormation",7359)
function friendAtk(a)
if a._panelType and a._panelType=="all_platform"then
a.proxy:onTestAllPlatformPk(a.friendData.server_id,a.friendData.pid,a.friendData,function()
end)
else
a.proxy:testAtk(g.mainData_TM.userdata["uid"],a.friendData["uid"],a.friendData)
end
end
_B(_M,"addBlackList",7228,"breakOff",7444,"dispose",2529)
_BT(_M,"getName",405) end)
_R("game/game_TM/modules_TM/friend/FriendProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
_BT(_M,"ctor",5691)
_B(_M,"initRelationTipsTab",7677,"getFriendData",669,"getFriendDataByUid",3620,"getBlackList",668,"todayReceiveTimes",670,"addFriend",6120,"onAddFriend",7520,"addBlack",4802,"onAddBlack",7112,"getRequestFriendList",4897,"onGetRequestFriendList",2887,"refuseAllFriend",4311,"onRefuseAllFriend",1531,"getRecommendFriendList",4310,"onGetRecommendFriendList",1531,"delFriend",4804,"onDelFriend",3285,"requestFriend",7344,"onRequestFriend",4679,"refuseFriend",4805,"onRefuseFriend",1862,"delBlack",4803,"onDelBlack",4588,"sendMsg",4817,"onSendMsg",3136,"requestFriendByName",4818,"onRequestFriendByName",6411)
function getReceiveEnergyList(a,b,c)local d=function(c,d)a:getReceiveEnergyListHandler(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_GET_RECEIVE_ENERGY_LIST,d,{g.mainData_TM.userdata.uid},c)end
_B(_M,"getReceiveEnergyListHandler",2698,"presentEnergy",4966,"onPresentEnergy",5347,"_seqPresentEnergyForList",6958)
function presentEnergyForList(a,b,c)if not b or#b==0 then if c then c()end return end local d=g.databaseManager_TM.currentConfigReader:getRawConfig()local e=(d and d.quick_send_energy_condition)or{30,2}if g.mainData_TM.userdata.level<e[1]and g.mainData_TM.userdata.vip<e[2]then a:_seqPresentEnergyForList(b,c)return end local f=function(d,e)a:onPresentEnergyForList(d,e,c,b)end g.network:sendMsg(g.netConst.CS_FRIEND_PRESENT_ENERGY_FOR_LIST,f,{b})end
_B(_M,"onPresentEnergyForList",4680,"receiveEnergy",5085)
function onReceiveEnergy(a,b,c,d,e)local f,h=a:getEnergyListDataByUid(e.uid)table.remove(a.energyListData,h)g.mainData.friendData.todayReceiveTimes=a:todayReceiveTimes()+1 local i=g.databaseManager_TM.currentConfigReader:getEnergyGiftNum()g.mainData_TM.userdata:addEnergy(i)if b and d then d()end sendNotification(g.netConst.CS_FRIEND_RECEIVE_ENERGY,e)end
_B(_M,"oneKeyReceiveAndPresent",4819)
function oneKeyReceiveAndPresentHandler(a,b,c,d)if type(b)~="table"then return end local e={}for f,h in ipairs(b)do local i,j=a:getEnergyListDataByUid(h)table.insert(e,i)table.remove(a.energyListData,j)end g.mainData.friendData:addTodayPresentUids(b)g.mainData_TM.userdata:addEnergy(a.energyGiftNum*#b)g.mainData.friendData.todayReceiveTimes=a:todayReceiveTimes()+#b if d then d(e)end end
_B(_M,"getEnergyListDataByUid",3394)
function testAtk(a,b,c,d)local e=function(b,c)a:onTestAtk(b,c,d)end g.network:sendMsg(g.netConst_TM.CS_FRIEND_USER_ATK,e,{b,c})end
_BT(_M,"onTestAtk",7255)
function onTestAllPlatformPk(a,b,c,d,e)local f=g.mainData_TM.userdata.currentConfig.top_fighting_times local h=function(b,c)if b.useNum then g.alertSuspend:showAlert(lang"translate_2211")else a:onTestAtk(b,c,d)if e then e()end end end g.network:sendMsg(g.netConst_TM.CS_ALLPLATFORM_RANK_FIGHT,h,{b,c})end
function onUserAtkOtherServer(a,b,c,d,e,f,h)local i=function(b,c)a:onTestAtk(b,c,f)if h then h()end end g.network:sendMsg(g.netConst.CS_USER_ATK_OTHER_SERVER,i,{b,c,d,e})end
_B(_M,"_onTestAllPlatformPkCB",103,"essentialData",680)
function mainMenuShowRedPoint(a)local b=false if a:showRedPoint2()or a:showRedPoint()then b=true end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HAOYOU,isShow=b})end
_BT(_M,"getFriendEnergyLimit",884)
_B(_M,"friendLimit",893)
if not _patchedRecheck5FriendProxyV1 then _patchedRecheck5FriendProxyV1=true function checkIsGetNumFull(a)local b=tonumber(a:getFriendEnergyLimit())or 0 local c=tonumber(a:todayReceiveTimes())or 0 return c>=b end function showRedPoint(a)if a:checkIsGetNumFull()then return false end return type(a.energyListData)=="table"and#a.energyListData>0 end function showRedPoint2(a)local b=(g and g.mainData_TM and string.find(_NAME or"","game_TM",1,true))and(g.mainData_TM.friendData or g.mainData.friendData)or(g and g.mainData and g.mainData.friendData)local c=b and b.requestFriendData return type(c)=="table"and#c>0 end end end)
