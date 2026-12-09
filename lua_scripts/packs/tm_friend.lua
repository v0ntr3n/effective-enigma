local _P=require("packs.init")local _SM=_P.sm local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=
_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru _R("game/game_TM/modules_TM/friend/FriendMorePanel",function()return
function(...)module(...,_SM"friend.FriendMorePanel",_PS)super=super.super FriendProxy=require(
"game.game_TM.modules_TM.friend.FriendProxy")FormationProxy=require("game.game_TM.modules_TM.formation.FormationProxy")
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")function ctor(self,options,data)super.ctor(
self,options)if type(data)~="table"then self:abortCtor()return end self.proxy=FriendProxy:ins()self.friendData=data local fd=g.mainData and g.mainData.friendData self.isFriend=(fd
~=nil and fd:checkFriendByUid(self.friendData.uid))or false self.isFriendOpen=g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_16)self._panelType=self.friendData.panelType self.proxy:checkDataAvialable(function(...)self:initlayout(
)end)end function initlayout(self)self:setOutSideClose(true)self.panel=g.baseJsonUI:new("UI_friend_info")self:addWidget(self.
panel)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.Label_guildName=
self.panel:getUIByName("Label_gongHui")self.Label_name=self.panel:getUIByName("Label_name")self.Label_fcV=self.panel:
getUIByName("Label_zhanDouLi")self.Image_icon=self.panel:getUIByName("Image_icon")self.label_level=self.panel:getUIByName(
"Label_level")self.label_title=self.panel:getUIByName("Label_title")self.Panel_num=self.panel:getUIByName("Panel_num")self.
Panel_num:setVisible(false)self.Image_vip=self.panel:getUIByName("Image_vip")self.Image_vip:setVisible(false)self.Image_vipBg
=self.panel:getUIByName("Image_vipBg")self.Image_vipBg:setVisible(false)self.Button_arrangement=self.panel:getUIByName(
"Button_arrangement")if g.SDKUtil.getAppleReviewState()then self.Button_arrangement:setVisible(false)end self.Button_chat=
self.panel:getUIByName("Button_chat")self.Button_delete=self.panel:getUIByName("Button_delete")self.Button_add=self.panel:
getUIByName("Button_add")self.Button_blacklist=self.panel:getUIByName("Button_blacklist")self.Button_pk=self.panel:
getUIByName("Button_pk")if g.SDKUtil.getAppleReviewState()then self.Button_pk:setVisible(false)end self.Button_mail=self.
panel:getUIByName("Button_mail")self.Button_collection=self.panel:getUIByName("Button_collection")self.Button_chat:
setVisible(false)self.Button_delete:setVisible(false)self.Button_add:setVisible(false)self.Button_blacklist:setVisible(false)
self.Button_mail:setVisible(false)self.Button_arrangement:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.Button_chat:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.Button_delete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.
Button_blacklist:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.Button_pk:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
self.Button_mail:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.Button_add:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
self.Button_collection:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(self.label_title,ccc3(0x2d,0x1a,
0x08))self.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)self.Panel_num:addChild(self.vipNumber)self.
vipNumber:setAnchorPoint(ccp(0,0))self:run()end function run(self)self.Label_guildName:setText(self.friendData["guild_name"]
or lang("friend_3"))if self.friendData.quality==nil or self.friendData.quality==0 then self.friendData.quality=1 end self.
Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(self.friendData.quality)))self.Label_name:setText(self.
friendData["uname"])self.Label_fcV:setText(self.friendData["fight_force"]or lang("friend_16"))self.label_level:setText(string
.format("LV.%s",self.friendData["level"]))self.vipNumber:setText(self.friendData["vip"]or 0)if not self.isFriendOpen then
self.Button_add:setVisible(false)self.Button_delete:setVisible(self.isFriendOpen)return end self:addNoter()self:setUserHead()
if self._panelType and self._panelType=="all_platform"then self.Button_add:setVisible(false)self.Button_delete:setVisible(
false)self.Button_mail:setVisible(false)self.Button_chat:setVisible(false)self.Button_blacklist:setVisible(false)self.panel:
getUIByName("Label_times"):setVisible(false)self.panel:getUIByName("Label_times"):setText(self.friendData.worldPkNum)local x,
y=self.Button_pk:getPosition()self.Button_pk:setPositionY(y+86)else self.panel:getUIByName("Label_times"):setVisible(false)
self.Button_add:setVisible(false)self.Button_delete:setVisible(self.isFriend)end end function addNoter(self)end function
removeNoter(self)end function setUserHead(self)local image=HeadIcon:new()local t_data={utid=self.friendData.utid,size=100,
quality=self.friendData.quality,fashionId=self.friendData.dress_id,frameId=self.friendData.avatar_id,title_id=self.friendData
.title_id}image:setData(t_data)self:addUserHead(image)end function addUserHead(self,image)self.profile=image if self.profile
then self.profile:setAnchorPoint(CCPoint(.5,.5))self.Image_icon:addChild(self.profile)end end function createTabEvent(self)
local tab={}tab["Button_arrangement"]=function(...)self:_openFormation()end tab["Button_mail"]=function(...)if g.mainData.
userdata.chat_barrage_close then g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),
nil)return end if g.mainData.userdata.vip>=self.proxy.chatMailVIP or g.mainData.userdata.level>=self.proxy.chatMailLV then g.
moduleManager.open(g.panelNameConst.mailSendPanel,{name=self.friendData["uname"],uid=self.friendData["uid"],quality=self.
friendData["quality"]})else g.tipsManager:showAlertSuspend(self.proxy.chatMailTips)end end tab["Button_chat"]=function(...)g.
moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_PRIVATE,toName=self.friendData.uname,quality=self
.friendData.quality})self:close()end tab["Button_delete"]=function(...)self:breakOff()end tab["Button_blacklist"]=function(
...)self:addBlackList()end tab["Button_pk"]=function(...)self:friendAtk()end tab["Button_add"]=function(...)self:breakOff()
end tab["Button_collection"]=function(...)self:collection()end return tab end function createTabSound(self)local tab={}tab[
"Button_arrangement"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_mail"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_delete"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_blacklist"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_pk"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_add"]=
g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_collection"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function
collection(self)if self._panelType and self._panelType=="all_platform"then local serverId,pid,uid=self.friendData["server_id"
],self.friendData["pid"],self.friendData["uid"]g.network:sendMsg(g.netConst_TM.CS_RANKLIST_COLLECT_INFO,function(ret,args)g.
moduleManager.open(g.panelNameConst_TM.collectionMainOtherPanel,{data=ret,friendData=self.friendData})end,{serverId,pid})end
end function _openFormation(self)if self._panelType and self._panelType=="all_platform"then local serverId,pid,uid=self.
friendData["server_id"],self.friendData["pid"],self.friendData["uid"]g.network:sendMsg("top.getWorldFormation",function(ret,
args)local heroFormationInfo=HeroFormationInfo:new()heroFormationInfo:init(ret)FormationProxy:ins().heroFormationInfo=
heroFormationInfo g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)end,{serverId,pid,
uid})else FormationProxy:ins():sendGetOtherPositionInfo(self.friendData["uid"])end end function friendAtk(self)if self.
_panelType and self._panelType=="all_platform"then self.proxy:onTestAllPlatformPk(self.friendData.server_id,self.friendData.
pid,self.friendData,function()end)else self.proxy:testAtk(g.mainData_TM.userdata["uid"],self.friendData["uid"],self.
friendData)end end function addBlackList(self)if not self.isFriendOpen then local tips=g.databaseManager.openSwitchReader:
preOpenDes(g.openSwitchConst.NODE_16)g.alertSuspend:showAlert(tips)return end local fun=function()self.proxy:addBlack(self.
friendData)self:close()end local str=string.format(lang("friend_17"),g.qualityColourConst.getColorStrByQid(self.friendData.
quality),self.friendData.uname)g.alertManager:showRichTextAlert(str,fun,lang("friend_18"),nil,lang("friend_19"),lang(
"friend_20"))end function breakOff(self)if not self.isFriendOpen then local tips=g.databaseManager.openSwitchReader:
preOpenDes(g.openSwitchConst.NODE_16)g.alertSuspend:showAlert(tips)return end if self.isFriend then local cb=function()self.
proxy:delFriend(self.friendData)self:close()end local str=string.format(lang("friend_50"),g.qualityColourConst.
getColorStrByQid(self.friendData.quality),self.friendData.uname)g.alertManager:showRichTextAlert(str,cb,lang("friend_18"),nil
,lang("friend_19"),lang("friend_20"))else self.proxy:requestFriend(self.friendData.uid)end end function dispose(self)self:
removeNoter()self.proxy=nil self.panel=nil super.dispose(self)end function getName(self)return g.panelNameConst_TM.
friendMorePanel end end end,true)_R("game/game_TM/modules_TM/friend/FriendProxy",function()return function(...)module(...,
seeall("core.BaseProxy"),package.seeall)function ins(self)_ins=_ins or self:new()return _ins end function ctor(self)super.
ctor(self)self.relationTipsTab=self:initRelationTipsTab()self.resetTime=10 self.lastResetTimeStamp=0 self.recommendFriendList
=nil self.energyGiftNum=g.databaseManager.currentConfigReader:getEnergyGiftNum()self.chatMailTips=lang("friend_25")self.
chatMailVIP=1 self.chatMailLV=40 end function initRelationTipsTab(self)local tab={}tab["friend"]=function()g.alertSuspend:
showAlert(lang("friend_26"),0,2)end tab["none"]=function()g.alertSuspend:showAlert(lang("friend_27"),0,2)end tab["requested"]
=function()end tab["blacked"]=function()end tab["request"]=function()g.alertSuspend:showAlert(lang("friend_28"),0,2)end tab[
"black"]=function()g.alertSuspend:showAlert(lang("friend_29"),0,2)end tab["ok"]=function()g.alertSuspend:showAlert(lang(
"friend_30"),0,2)end tab["request_each_other"]=function()g.alertSuspend:showAlert(lang("friend_31"),0,2)end tab[
"black_each_other"]=function()end return tab end function getFriendData(self)return g.mainData.friendData.friendList end
function getFriendDataByUid(self,uid)for _,fdata in ipairs(self:getFriendData())do if fdata["uid"]==uid then return fdata end
end return nil end function getBlackList(self)return g.mainData.friendData.blackList end function todayReceiveTimes(self)
return g.mainData.friendData.todayReceiveTimes end function addFriend(self,friendData)if g.mainData.friendData:
checkFriendLimit()then g.alertSuspend:showAlert(lang("friend_32"),0,2)return end local callBackFun=function(ret,args)self:
onAddFriend(ret,args,friendData)end g.network:sendMsg(g.netConst.CS_FRIEND_ADDFRIEND,callBackFun,{friendData.uid})end
function onAddFriend(self,ret,args,friendData)if ret.ret=="ok"then g.mainData.friendData:addFriend(friendData
)sendNotification(g.noteConst.FRIEND_CONSENT_FRIEND,friendData)elseif ret.ret=="user_exceed_max"then g.alertSuspend:
showAlert(lang("friend_33"),0,2)return elseif ret.ret=="friend_exceed_max"then g.alertSuspend:showAlert(lang("friend_34"),0,2
)return elseif ret.ret=="invalidrs"then g.alertSuspend:showAlert(lang("friend_35"),0,2)return elseif ret.ret=="failed"then g.
alertSuspend:showAlert(lang("friend_36"),0,2)return end if self.relationTipsTab[ret.rs]then self.relationTipsTab[ret.rs]()end
end function addBlack(self,friendData)local callBackFun=function(ret,args)self:onAddBlack(ret,args,friendData)end g.network:
sendMsg(g.netConst.CS_FRIEND_ADDBLACK,callBackFun,{friendData.uid})end function onAddBlack(self,ret,args,fData)if self.
relationTipsTab[ret.rs]then self.relationTipsTab[ret.rs]()end local friendData=nil if ret["fUserInfo"]then friendData=ret[
"fUserInfo"][1]else return end if g.mainData.friendData:checkFriendByUid(friendData.uid)then g.mainData.friendData:
removeFriend(friendData)end if not g.mainData.friendData:checkBlackListByUid(friendData["uid"])then g.mainData.friendData:
addBlackPlayer(friendData)sendNotification(g.noteConst.FRIEND_ADD_FRIEND_TO_BLACK,fData)end end function
getRequestFriendList(self,cbFun,isNotShowLoading)local callBackFun=function(ret,args)self:onGetRequestFriendList(ret,args,
cbFun)end g.network:sendMsg(g.netConst.CS_FRIEND_GETREQUESTFRIENDLIST,callBackFun,{},isNotShowLoading)end function
onGetRequestFriendList(self,ret,args,cbFun)g.mainData.friendData.requestFriendData=ret if cbFun then cbFun(ret)end end
function refuseAllFriend(self,fun)local callBackFun=function(ret,args)self:onRefuseAllFriend(ret,args,fun)end g.network:
sendMsg(g.netConst.CS_FRIEND_REFUSE_ALL_FRIEND,callBackFun)end function onRefuseAllFriend(self,ret,args,fun)if fun then fun(
ret)end end function getRecommendFriendList(self,cbFn)local callBackFun=function(ret,args)self:onGetRecommendFriendList(ret,
args,cbFn)end g.network:sendMsg(g.netConst.CS_FRIEND_GETRECOMMENDFRIENDLIST,callBackFun)end function
onGetRecommendFriendList(self,ret,args,cbFn)if cbFn then cbFn(ret)end end function delFriend(self,friendData)local
callBackFun=function(ret,args)self:onDelFriend(ret,args,friendData)end g.network:sendMsg(g.netConst.CS_FRIEND_DELFRIEND,
callBackFun,{friendData.uid})end function onDelFriend(self,ret,args,friendData)g.mainData.friendData:removeFriend(friendData
)sendNotification(g.noteConst.FRIEND_DEL_FRIEND,friendData)end function requestFriend(self,uid,fn)if g.mainData.friendData:
checkFriendLimit()then g.alertSuspend:showAlert(lang("friend_32"),0,2)return end if g.mainData.friendData:checkFriendByUid(
uid)then g.alertSuspend:showAlert(lang("friend_37"),0,2)return end if g.mainData.friendData:checkBlackListByUid(uid)then g.
alertSuspend:showAlert(lang("friend_38"),0,2)return end local callBackFun=function(ret,args)self:onRequestFriend(ret,args,fn)
end g.network:sendMsg(g.netConst.CS_FRIEND_REQUESTFRIEND,callBackFun,{uid})end function onRequestFriend(self,ret,args,fn)if
ret~=nil and self.relationTipsTab[ret.rs]~=nil then self.relationTipsTab[ret.rs]()end if fn then fn()end end function
refuseFriend(self,friendData)local callBackFun=function(ret,args)self:onRefuseFriend(ret,args,friendData)end g.network:
sendMsg(g.netConst.CS_FRIEND_REFUSEFRIEND,callBackFun,{friendData.uid})end function onRefuseFriend(self,ret,args,friendData
)sendNotification(g.noteConst.FRIEND_REFUSE_FRIEND,friendData)end function delBlack(self,friendData)local callBackFun=
function(ret,args)self:onDelBlack(ret,args,friendData)end g.network:sendMsg(g.netConst.CS_FRIEND_DELBLACK,callBackFun,{
friendData.uid})end function onDelBlack(self,ret,args,friendData)g.alertSuspend:showAlert(lang("friend_39"),0,2)g.mainData.
friendData:removeBlackPlayer(friendData)sendNotification(g.noteConst.FRIEND_DEL_BLACK_FRIEND,friendData)end function sendMsg(
self,uid,message)local callBackFun=function(ret,args)self:onSendMsg(ret,args)end g.network:sendMsg(g.netConst.
CS_FRIEND_SENDMSG,callBackFun,{uid,message})end function onSendMsg(self,ret,args)if ret.ret=="ok"then g.alertSuspend:
showAlert(lang("friend_40"),0,2)end end function requestFriendByName(self,uname,cbFun)local fun=function(ret,args)self:
onRequestFriendByName(ret,args,cbFun)end g.network:sendMsg(g.netConst.CS_FRIEND_REQUEST_FRIEND_BY_UNAME,fun,{uname})end
function onRequestFriendByName(self,ret,args,cbFun)if ret=="sensitive_word"then g.alertSuspend:showAlert(lang(
"translate_2427"))return end if ret.ret=="name_not_found"then g.alertSuspend:showAlert(lang("friend_41"))return end if
"request"==ret.rs then if cbFun then cbFun()end end if self.relationTipsTab[ret.rs]then self.relationTipsTab[ret.rs]()end end
function getReceiveEnergyList(self,cbFun,isNotShowLoading)local fun=function(ret,args)self:getReceiveEnergyListHandler(ret,
args,cbFun)end g.network:sendMsg(g.netConst.CS_FRIEND_GET_RECEIVE_ENERGY_LIST,fun,{g.mainData.userdata.uid},isNotShowLoading)
end function getReceiveEnergyListHandler(self,ret,args,cbFun)self.energyListData=ret if ret and cbFun then cbFun(ret)end end
function presentEnergy(self,array,cbFun)local fun=function(ret,args)self:onPresentEnergy(ret,args,cbFun,array)end g.network:
sendMsg(g.netConst.CS_FRIEND_PRESENT_ENERGY,fun,{array})end function onPresentEnergy(self,ret,args,cbFun,array)if ret.ret==
"notFriend"then g.alertSuspend:showAlert(lang("friend_42"))return end if ret.ret=="ok"then g.mainData.friendData:
addTodayPresentUids(array)if cbFun then cbFun()end end end function presentEnergyForList(self,array,cbFun)local fun=function(
ret,args)self:onPresentEnergyForList(ret,args,cbFun,array)end g.network:sendMsg(g.netConst.CS_FRIEND_PRESENT_ENERGY_FOR_LIST,
fun,{array})end function onPresentEnergyForList(self,ret,args,cbFun,array)if ret=="ok"then g.mainData.friendData:
addTodayPresentUids(array)if cbFun then cbFun()end end end function receiveEnergy(self,friendData,cbFun)local fun=function(
ret,args)self:onReceiveEnergy(ret,args,cbFun,friendData)end g.network:sendMsg(g.netConst.CS_FRIEND_RECEIVE_ENERGY,fun,{
friendData.uid})end function onReceiveEnergy(self,ret,args,cbFun,friendData)local fdata,idx=self:getEnergyListDataByUid(
friendData.uid)table.remove(self.energyListData,idx)g.mainData.friendData.todayReceiveTimes=self:todayReceiveTimes()+1 local
energyNum=g.databaseManager.currentConfigReader:getEnergyGiftNum()g.mainData.userdata:addEnergy(energyNum)if ret and cbFun
then cbFun()end sendNotification(g.netConst.CS_FRIEND_RECEIVE_ENERGY,friendData)end function oneKeyReceiveAndPresent(self,
array,cbFun)local fun=function(ret,args)self:oneKeyReceiveAndPresentHandler(ret,args,cbFun)end g.network:sendMsg(g.netConst.
CS_FRIEND_ONE_KEY_RECEIVE_AND_PRESENT,fun,{array})end function oneKeyReceiveAndPresentHandler(self,ret,args,cbFun)local temp=
{}for index,uid in ipairs(ret)do local fdata,idx=self:getEnergyListDataByUid(uid)table.insert(temp,fdata)table.remove(self.
energyListData,idx)end g.mainData.friendData:addTodayPresentUids(ret)g.mainData.userdata:addEnergy(self.energyGiftNum*#ret)g.
mainData.friendData.todayReceiveTimes=self:todayReceiveTimes()+#ret if cbFun then cbFun(temp)end end function
getEnergyListDataByUid(self,uid)for index,data in ipairs(self.energyListData)do if data["uid"]==uid then return data,index
end end end function testAtk(self,user_uid,friend_uid,friendData)local fun=function(ret,args)self:onTestAtk(ret,args,
friendData)end g.network:sendMsg(g.netConst_TM.CS_FRIEND_USER_ATK,fun,{user_uid,friend_uid})end function onTestAtk(self,ret,
args,friendData)local data={}data["fightReport"]=ret local heroInfo=g.mainData_TM.herosData:getMajorHeroInfo()data["myInfo"]=
{name=g.mainData_TM.userdata.uname,fc=g.mainData_TM.userdata.fc,htid=g.mainData_TM.userdata.utid,quality=heroInfo:getQuality(
)}data["oppoInfo"]={name=friendData["uname"],fc=friendData["fight_force"],htid=friendData["utid"],quality=friendData[
"quality"]}g.battleManager_TM:creatFight(g.fightConst.COPY_FRIEND,data)end function onTestAllPlatformPk(self,serverId,pid,
friendData,endCallBack)local limitNum=g.mainData_TM.userdata.currentConfig.top_fighting_times local fun=function(ret,args)if
ret.useNum then g.alertSuspend:showAlert(lang("translate_2211"))else self:onTestAtk(ret,args,friendData)if endCallBack then
endCallBack()end end end g.network:sendMsg(g.netConst_TM.CS_ALLPLATFORM_RANK_FIGHT,fun,{serverId,pid})end function
onUserAtkOtherServer(self,sid,pid,othersid,otherpid,friendData,endCallBack)local fun=function(ret,args)self:onTestAtk(ret,
args,friendData)if endCallBack then endCallBack()end end g.network:sendMsg(g.netConst.CS_USER_ATK_OTHER_SERVER,fun,{sid,pid,
othersid,otherpid})end function _onTestAllPlatformPkCB(ret,args,friendData)end function essentialData(self)return(g.mainData
and g.mainData.friendData)and{g.mainData.friendData}or{}end function checkIsGetNumFull(self)local limit=self:
getFriendEnergyLimit()local getNum=self:todayReceiveTimes()if getNum<limit then return false end return true end function
showRedPoint(self)local bool=true local isShow=self:checkIsGetNumFull()if isShow or#self.energyListData==0 then bool=false
end return bool end function showRedPoint2(self)local bool=#g.mainData.friendData.requestFriendData>0 return bool end
function mainMenuShowRedPoint(self)local bool=false if self:showRedPoint2()or self:showRedPoint()then bool=true end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HAOYOU,isShow=bool})end function
getFriendEnergyLimit(self)return g.databaseManager.currentConfigReader:getFriendEnergyLimit()end function friendLimit(self)
return g.mainData.friendData:friendLimit()end end end,true)
