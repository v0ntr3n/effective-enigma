local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/worldTeam/WorldTeamBonusPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
_B(_M,"ctor",3753)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_teamBonus")
a:addWidget(a.panel)
a.label_des1=a.panel:getUIByName("Label_des1")
a.label_des2=a.panel:getUIByName("Label_des2")
a.label_add1=a.panel:getUIByName("Label_add1")
a.label_add2=a.panel:getUIByName("Label_add2")
local b=a.proxy.worldTeamConfig["active_reward_add"]/100
local c=a.proxy.worldTeamConfig["clan_reward_add"]/100
local d=a.proxy.teamInfo:getRealPlayerNum()
local e=a.proxy.teamInfo:getLeaderGuildPlayerNum()
a.label_add1:setText(string.format("%s%%",b*d))
a.label_add2:setText(string.format("%s%%",c*e))
a.label_des1:setText(string.format(a.label_des1:getStringValue(),(b).."%"))
a.label_des2:setText(string.format(a.label_des2:getStringValue(),(c).."%"))
end
function getName(a)return g.panelNameConst.worldTeamBonusPanel end end)
_R("game/modules/worldTeam/WorldTeamBuyRewardNumPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
function ctor(a,b,c)
super.ctor(a)
a.args=c
a.proxy=WorldTeamProxy:ins()
a.restBuyNum=a.proxy.worldTeamInfo:getRestBuyNum()
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_buyNum")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_num=a.panel:getUIByName("Label_num")
a.label_cost=a.panel:getUIByName("Label_cost")
a.label_content2=a.panel:getUIByName("Label_content2")
a.label_content2:setText(string.format(lang("world_team_15"),a.restBuyNum))
a.panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
_B(_M,"createEventTable",6926,"createTabSound",4876)
function updateBuyNum(a,b)
a.buy_num=b
if(a.buy_num>a.restBuyNum)then
a.buy_num=a.restBuyNum
end
if(a.buy_num<0)then
a.buy_num=0
end
local c=0
local d=a.proxy.worldTeamInfo["buy_num"]
local e=d+1
local f=e+a.buy_num-1
for g=e,f do
c=c+a.proxy.buyRewardCostMap[g]
end
a.buy_cost=c
a.label_num:setText(a.buy_num)
a.label_cost:setText(a.buy_cost)
end
function onButtonConfirm(a)
local b=nil
if(a.args and a.args["buy_call"])then
b=a.args["buy_call"]
end
local c=nil
if(a.args and a.args["callback"])then
c=a.args["callback"]
end
if(a.buy_num>0)then
a.proxy:sendBuyRewardNum(a.buy_num,a.buy_cost,function()
if b then
b()
end
if c then
c()
end
end)
a:close()
end
end
function onButtonCancel(a)
if(a.args and a.args["cancel_call"])then
a.args["cancel_call"]()
end
a:close()
end
function onButtonChangeNum(a,b)a:updateBuyNum(a.buy_num+b)end
function getName(a)return g.panelNameConst.worldTeamBuyRewardNumPanel end end)
_R("game/modules/worldTeam/WorldTeamChatPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
EditBox=_RU"EditBox"
maxLength=40
_B(_M,"ctor",3753)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_chat")
a:addWidget(a.panel)
a.panel:getUIByName("Image_bg"):setTouchEnabled(true)
a.panel:getUIByName("Label_content"):setVisible(false)
a.panel:getUIByName("Button_send"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:getUIByName("Button_send"):setTitleOffsetPosition(ccp(0,2))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_head=a.panel:getUIByName("Image_head")
local b=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
local c=string.format("%sbarrage/%s.png",g.resPathConst.Icon,b["barrage_head"][g.mainData.userdata.sex])
a.image_head:loadTexture(c)
a:createInputBox()
end
function createInputBox(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(330,120),nil,true)
a.inputBox:setPosition(ccp(4,-1))
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("world_team_16"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(20)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(a:getTouchPriority())
a.panel:getUIByName("Image_contentBg"):addNode(a.inputBox)
end
_B(_M,"createEventTable",2638,"createTabSound",1323)
function onButtonSend(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a.inputBox:getText()
if(b=="")then
g.alertSuspend:showAlert(lang("world_team_17"))
return
end
if not g.stringUtil.utfStrCheck(b)then
g.alertSuspend:showAlert(lang("world_team_18"))
return
end
a.proxy:sendSendInfo(b)
a:close()
end
_B(_M,"setTouchPriorityForSelf",3734)
function getName(a)return g.panelNameConst.worldTeamChatPanel end end)
_R("game/modules/worldTeam/WorldTeamInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldTeamInfoItem=_RM"worldTeam.component.WorldTeamInfoItem"
WorldTeamInviteProxy=_RM"worldTeam.WorldTeamInviteProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=WorldTeamProxy:ins()
WorldTeamInviteProxy:ins().is_show_main_btn=false
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_information")
a:addWidget(a.panel)
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regCellCreater(a.cellCreater,a)
a.listView:regUI(a.panel:getUIByName("ListView_report"),nil,170,0,1,600)
a:updateList()
end
function cellCreater(a)
local b=a.listView:getCellByCellTypeFromPool("rankItem")
if b==nil then
b=WorldTeamInfoItem:new()
b:setCellType("rankItem")
b.matchCallback=function(b)a:omMatchTeamOk(b)end
end
return b
end
function updateList(a)
local b={}
for c,d in pairs(a.proxy.inviteInfo)do
table.insert(b,d)
end
a.listView:resetData(b)
end
function omMatchTeamOk(a,b)
if(b=="ok")then
g.moduleManager.open(g.panelNameConst.worldTeamRoomPanel)
a:close()
elseif(b=="no_team")then
g.alertSuspend:showAlert(lang("world_team_19"))
a:updateList()
elseif(b=="full")then
g.alertSuspend:showAlert(lang("world_team_20"))
a:updateList()
end
end
function close(a)WorldTeamInviteProxy:ins():setIsShowMainBtn(false)super.close(a)end
function getName(a)return g.panelNameConst.worldTeamInfoPanel end end)
_R("game/modules/worldTeam/WorldTeamInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
WorldTeamInviteItem=_RM"worldTeam.component.WorldTeamInviteItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b,c)
super.ctor(a)
a.list=c
table.sort(a.list,a.sortList)
a.proxy=WorldTeamProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_invite")
a:addWidget(a.panel)
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regCellCreater(a.cellCreater,a)
a.listView:regUI(a.panel:getUIByName("ListView_report"),nil,135,0,1,580)
a.listView:resetData(a.list)
end
_B(_M,"sortList",1261)
function cellCreater(a)
local b=a.listView:getCellByCellTypeFromPool("rankItem")
if b==nil then
b=WorldTeamInviteItem:new()
b:setCellType("rankItem")
b.inviteCallback=function(b)a:onInviteOk(b)end
end
return b
end
function onInviteOk(a,b)
local c=nil
for d,e in ipairs(a.list)do
if(e["uid"]==b)then
c=d
break
end
end
if(c)then
table.remove(a.list,c)
a.listView:resetData(a.list)
end
end
function getName(a)return g.panelNameConst.worldTeamInvitePanel end end)
_R("game/modules/worldTeam/WorldTeamInviteProxy",function(...) module(...,_SC"BaseProxy",_PS)is_show_main_btn=nil _ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.is_show_main_btn=false
a.inviteInfo={}
a:regPush()
end
function regPush(a)
g.network:regPushCallback("push.worldteam.invite",function(b)a:onPushInvite(b)end)
end
function onPushInvite(a,b)
local c=b[1]
a.inviteInfo[c]=b
sendNotification(g.noteConst.WORLD_TEAM_PUSH_INVITE)
a:setIsShowMainBtn(true)
end
function setIsShowMainBtn(a,b)
a.is_show_main_btn=b
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_KAIFUZUDUI})
end end)
_R("game/modules/worldTeam/WorldTeamLogoffPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a)
a.cb=c["cb"]
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_logoff_tips")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
_B(_M,"createEventTable",2618)
function onButtonConfirm(a)
if(a.cb)then
a.cb()
end
a:close()
end
function getName(a)return g.panelNameConst.worldTeamLogoffPanel end end)
_R("game/modules/worldTeam/WorldTeamMemberPopPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
member=nil
function ctor(a,b,c)
super.ctor(a)
a.member=c["member"]
a.index=c["index"]
a.proxy=WorldTeamProxy:ins()
a:initLayout()
a:setOutSideClose(true,true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_roomItem_pop")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_tips=a.panel:getUIByName("Image_tips")
a.image_tips:setTouchEnabled(true)
a.panel:getUIByName("Panel_9"):setTouchEnabled(false)
local b=a.panel:getUIByName("Panel_location"..a.index)
local c,d=b:getPosition()
a.image_tips:setPosition(ccp(c,d))
if(a.proxy.teamInfo:isLeader()==false)then
a.panel:getUIByName("Button_out"):setVisible(false)
end
end
function createEventTable(a)
local b={}
b["Button_chakan"]=function()a:onButtonChakan()end
b["Button_out"]=function()a:onButtonOut()end
return b
end
function createTabSound(a)
local b={}
b["Button_chakan"]=2
b["Button_out"]=2
return b
end
function onButtonChakan(a)a.proxy:sendGetFormation(a.member)a:close()end
function onButtonOut(a)
local b=function()AudioEngine.playEffectByID(503)end
a.proxy:sendKick(a.member["index"],b)
a:close()
end
_B(_M,"onKickOk",2)
function getName(a)return g.panelNameConst.worldTeamMemberPopPanel end end)
_R("game/modules/worldTeam/WorldTeamProxy",function(...) module(...,_SC"BaseProxy",_PS)
TeamInfo=_RM"worldTeam.struct.TeamInfo"
WorldTeamInfo=_RM"worldTeam.struct.WorldTeamInfo"
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
FormationProxy=_RM"formation.FormationProxy"
WorldTeamBattleReportProxy=_RM"worldTeam.fight.WorldTeamBattleReportProxy"
WorldTeamInviteProxy=_RM"worldTeam.WorldTeamInviteProxy"
worldTeamInfo=nil
rankInfo=nil
teamInfo=nil
inviteInfo=nil
is_can_chat=nil
is_auto_ready=nil
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.inviteInfo=WorldTeamInviteProxy:ins().inviteInfo
a.is_can_chat=true
a.autoStartLock=false
a:initConfig()
a:regPush()
end
function initConfig(a)
a.reward_list={}
local b=g.databaseManager.worldTeamRankRewardReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.worldTeamRankRewardReader:getRowById(d)
a.reward_list[c]=e
end
a.worldTeamConfig=g.databaseManager.worldTeamConfigReader:getRowById(1)
local f=a.worldTeamConfig["costNum"]
a.buyRewardCostMap={}
local h=0
for i,j in ipairs(f)do
local k=j[1]
for l=h+1,k do
a.buyRewardCostMap[l]=j[2]
end
h=k
end
a.title_list={}
local m=g.databaseManager.worldTeamTitleReader:getAllIds()
for n,o in ipairs(m)do
local p=g.databaseManager.worldTeamTitleReader:getRowById(o)
a.title_list[n]=p
end
end
function isInDoubleRewardTime(a)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getDateByTime(b)
local d=c.hour*10000+c.min*100+c.sec
print("isInDoubleRewardTime",d)
for e,f in ipairs(a.worldTeamConfig["doubleRewardTime"])do
if d>=f[1]and(d<=f[2])then
return true
end
end
return false
end
function regPush(a)
g.network:regPushCallback("push.worldteam.join",function(b)a:onPushJoin(b)end)
g.network:regPushCallback("push.worldteam.quit",function(b)a:onPushQuit(b)end)
g.network:regPushCallback("push.worldteam.ready",function(b)a:onPushReady(b)end)
g.network:regPushCallback("push.worldteam.chat",function(b)a:onPushChat(b)end)
g.network:regPushCallback("push.worldteam.adjust",function(b)a:onPushAdjust(b)end)
g.network:regPushCallback("push.worldteam.kick",function(b)a:onPushKick(b)end)
g.network:regPushCallback("push.worldteam.changeLeader",function(b)a:onPushChangeLeader(b)end)
g.network:regPushCallback("push.worldteam.startMatch",function(b)a:onPushStartMatch(b)end)
g.network:regPushCallback("push.worldteam.stopMatch",function(b)a:onPushStopMatch(b)end)
g.network:regPushCallback("push.worldteam.doneBattle",function(b)a:onPushDoneBattle(b)end)
end
function onPushDoneBattle(a,b)
a.autoStartLock=true
a.teamInfo:clearMemberReady()
a.data_doneBattle=b
a.worldTeamInfo:addRewardNum(1)
a.worldTeamInfo:addPoint(b["point"]+b["point_bonus"])
if g.mainData.activityBackData:isBackOpen()then
local c=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_5)
b["world_team_coin"]=b["world_team_coin"]*c
end
local d=b["world_team_coin"]+b["world_team_coin_bonus"]
g.mainData.userdata.world_team_coin=g.mainData.userdata.world_team_coin+d
sendNotification(g.noteConst.WORLD_TEAM_PUSH_DONE_BATTLE)
WorldTeamBattleReportProxy:ins():parseData(b)
g.moduleManager.open(g.sceneNameConst.worldTeamBattleReportScene,nil,true)
end
function onPushStopMatch(a,b)
if(b["ret"]=="ok")then
sendNotification(g.noteConst.WORLD_TEAM_PUSH_STOP_MATCH)
end
end
function onPushStartMatch(a,b)
if(b["ret"]=="ok")then
sendNotification(g.noteConst.WORLD_TEAM_PUSH_START_MATCH)
end
end
function onPushChangeLeader(a,b)
if(a.teamInfo==nil)then return end
if(b["ret"]=="ok")then
local c=a.teamInfo:isLeader()
if(c)then
a.teamInfo=nil
else
a.teamInfo=TeamInfo:new()
a.teamInfo:init(b["team_info"])
end
sendNotification(g.noteConst.WORLD_TEAM_PUSH_CHANGE_LEADER,c)
end
end
function onPushKick(a,b)
local c=a.teamInfo:kickMember(b["index"])
local d=c["extra"]["server_id"]
local e=c["extra"]["uid"]
local f=g.mainData.userdata.uid==e and(g.mainData.userdata.server_id==d)
if(f)then
a.teamInfo=nil
end
sendNotification(g.noteConst.WORLD_TEAM_KICK_OK,f)
end
function onPushAdjust(a,b)
if(a.teamInfo==nil)then return end
if(b["ret"]=="ok")then
a.teamInfo:adjust(b["source_pos"],b["tar_pos"])
sendNotification(g.noteConst.WORLD_TEAM_PUSH_JOIN)
end
end
function onPushJoin(a,b)
if(a.teamInfo==nil)then return end
local c=a.teamInfo:getIndexMap()
if(b["ret"]=="ok")then
a.teamInfo=TeamInfo:new()
a.teamInfo:init(b["team_info"])
local d=a.teamInfo:getIndexMap()
local e={}
for f,h in pairs(d)do
if(not c[f])then
e[f]=true
end
end
sendNotification(g.noteConst.WORLD_TEAM_PUSH_JOIN,e)
end
end
function onPushQuit(a,b)
if(a.teamInfo==nil)then return end
a.teamInfo=TeamInfo:new()
a.teamInfo:init(b["team_info"])
sendNotification(g.noteConst.WORLD_TEAM_PUSH_QUIT)
end
function onPushReady(a,b)
if(a.teamInfo==nil)then return end
a.teamInfo:setMemberReady(b["index"],b["isReady"])
sendNotification(g.noteConst.WORLD_TEAM_PUSH_READY)
end
function onPushInvite(a,b)
local c=b[1]
a.inviteInfo[c]=b
sendNotification(g.noteConst.WORLD_TEAM_PUSH_INVITE)
end
function onPushChat(a,b)
if(a.is_can_chat==false)then
return
end
sendNotification(g.noteConst.WORLD_TEAM_PUSH_CHAT,b)
end
function getCurrentReward(a,b)
if(b>0)then
for c,d in ipairs(a.reward_list)do
local e,f=d["rank"][1],d["rank"][2]
if(b>=e and(b<=f))then
return d
end
end
end
end
function getTargetReward(a,b)
if(b<=0)then
return a.reward_list[#a.reward_list]
elseif(b==1)then
return a.reward_list[1]
else
for c=#a.reward_list,1,-1 do
local d=a.reward_list[c]
local e,f=d["rank"][1],d["rank"][2]
if(b>f)then
return d
end
end
end
end
function getTeamRewardAdd(a)
local b=a.worldTeamConfig["active_reward_add"]
local c=a.worldTeamConfig["clan_reward_add"]
local d=a.teamInfo:getRealPlayerNum()
local e=a.teamInfo:getLeaderGuildPlayerNum()
return b*d+c*e
end
function checkOpenWorldTeam(a)
g.network:sendMsg("worldteam.getWorldTeamInfo",
function(a,b)
if(a["ret"]=="no")then
g.alertSuspend:showAlert(lang("translate_1203"))
else
g.moduleManager.open(g.sceneNameConst.worldTeamScene,nil,true)
end
end)
end
function sendGetWorldTeamInfo(a,b)
g.network:sendMsg("worldteam.getWorldTeamInfo",
function(c,d)
a:onGetWorldTeamInfo(c,d,b)
end)
end
function onGetWorldTeamInfo(a,b,c,d)
a.worldTeamInfo=WorldTeamInfo:new()
a.worldTeamInfo:init(b)
local e=g.databaseManager.vipReader:getWorldTeamOffrewardTime(g.mainData.userdata.vip)
a.worldTeamInfo["rewardNum_free"]=a.worldTeamConfig["rewardNum"]
a.worldTeamInfo["no_reward_num_total"]=e
if(b["myTeamInfo"]["ret"]=="ok")then
a.teamInfo=TeamInfo:new()
a.teamInfo:init(b["myTeamInfo"]["team_info"])
end
if(d)then
d()
end
end
function sendGetRankList(a,b)
g.network:sendMsg("worldteam.getRankList",
function(c,d)
a:onGetRankList(c,d,b)
end)
end
function onGetRankList(a,b,c,d)
a.rankInfo=b
if(d)then
d()
end
end
_B(_M,"sendGetRecord",2,"onGetRecord",2)
function sendBuyRewardNum(a,b,c,d)
if(a.worldTeamInfo:isInAttackTime()==false)then
g.alertSuspend:showAlert(lang("world_team_21"))
return
end
if(b>a.worldTeamInfo:getRestBuyNum())then
g.alertSuspend:showAlert(lang("world_team_22"))
return
end
if(g.mainData.userdata.gold<c)then
g.alertSuspend:showAlert(lang("world_team_23"))
return
end
g.network:sendMsg("worldteam.buyRewardNum",
function(e,f)
a:onBuyRewardNum(e,f,b,c,d)
end,{b})
end
function onBuyRewardNum(a,b,c,d,e,f)
if(b["ret"]=="ok")then
a.worldTeamInfo:addBuyNum(d)
g.mainData.userdata.gold=g.mainData.userdata.gold-e
if(f)then
f()
end
g.alertSuspend:showAlert(lang("world_team_24"))
sendNotification(g.noteConst.WORLD_TEAM_UPDATE_REWARD_NUM)
end
end
function sendGetOnlineFriend(a,b)
if(g.mainData.userdata.guild_id==0)then
g.alertSuspend:showAlert(lang("world_team_25"))
return
end
g.network:sendMsg("worldteam.getGuildMember",
function(c,d)
a:onGetOnlineFriend(c,d,b)
end)
end
function onGetOnlineFriend(a,b,c,d)
if(d)then
d(b)
end
end
function sendInvite(a,b,c)
g.network:sendMsg("worldteam.invite",
function(b,d)
a:onInvite(b,d,c)
end,{b})
end
function onInvite(a,b,c,d)
if(b["ret"]=="ok")then
if(d)then
d(c[1])
end
end
end
function sendOneKeyInvite(a,b)
if(a.worldTeamInfo:isInAttackTime()==false)then
g.alertSuspend:showAlert(lang("world_team_21"))
return
end
g.network:sendMsg("worldteam.oneKeyInvite",
function(c,d)
a:onOneKeyInvite(c,d,b)
end)
end
function onOneKeyInvite(a,b,c,d)
if(b["ret"]=="ok")then
local e=a.teamInfo:getIndexMap()
a.teamInfo=TeamInfo:new()
a.teamInfo:init(b["team_info"])
local f=a.teamInfo:getIndexMap()
local g={}
for h,i in pairs(f)do
if(not e[h])then
g[h]=true
end
end
if(d)then
d(g)
end
end
end
_B(_M,"sendGetMyTeamInfo",2,"onGetMyTeamInfo",2)
function sendCreateTeam(a,b)
if(a.worldTeamInfo:getCurrentRewardNum()<=0 and a.worldTeamInfo:getCurrentNoRewardNum()<=0)then
g.alertSuspend:showAlert(lang("translate_968"))
return
end
if(a.worldTeamInfo:isInAttackTime()==false)then
g.alertSuspend:showAlert(lang("world_team_21"))
return
end
g.network:sendMsg("worldteam.createTeam",
function(c,d)
a:onCreateTeam(c,d,b)
end)
end
function onCreateTeam(a,b,c,d)
a.teamInfo=TeamInfo:new()
a.teamInfo:init(b["team_info"])
if(d)then
d()
end
end
_B(_M,"sendDismissTeam",2,"onDismissTeam",2)
function sendMatchTeam(a,b,c)
if(a.worldTeamInfo:getCurrentRewardNum()<=0 and a.worldTeamInfo:getCurrentNoRewardNum()<=0)then
g.alertSuspend:showAlert(lang("translate_968"))
return
end
if(a.worldTeamInfo:isInAttackTime()==false)then
g.alertSuspend:showAlert(lang("world_team_21"))
return
end
if(a.teamInfo)then
g.alertSuspend:showAlert(lang("world_team_26"))
return
end
g.network:sendMsg("worldteam.matchTeam",
function(d,e)
a:onMatchTeam(d,e,b,c)
end,{b})
end
function onMatchTeam(a,b,c,d,e)
if(b["ret"]=="ok")then
a.teamInfo=TeamInfo:new()
a.teamInfo:init(b["team_info"])
elseif(b["ret"]=="no_team"and(d==nil))then
g.alertSuspend:showAlert(lang("world_team_27"))
end
if(d)then
a.inviteInfo[d]=nil
end
if(e)then
e(b["ret"])
end
end
_B(_M,"sendChangeTeam",2,"onChangeTeam",2)
function sendSendInfo(a,b,c)
g.network:sendMsg("worldteam.sendInfo",
function(b,d)
a:onSendInfo(b,d,c)
end,{b})
end
function onSendInfo(a,b,c,d)
if(d)then
d()
end
end
function sendGetFormation(a,b,c)
local d,e,f=b["extra"]["server_id"],b["extra"]["pid"],b["extra"]["uid"]
g.network:sendMsg("worldteam.getFormation",
function(b,d)
a:onGetFormation(b,d,c)
end,{d,e,f})
end
function onGetFormation(a,b,c,d)
local e=HeroFormationInfo:new()
e:init(b)
FormationProxy:ins().heroFormationInfo=e
g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_hero"]=true},true)
if(d)then
d()
end
end
function sendSetOpenStatus(a,b)
local c=(a.teamInfo["is_allow"]+1)%2
g.network:sendMsg("worldteam.setOpenStatus",
function(c,d)
a:onSetOpenStatus(c,d,b)
end,{c})
end
function onSetOpenStatus(a,b,c,d)
if(b["ret"]=="ok")then
a.teamInfo["is_allow"]=c[1]
if(d)then
d()
end
end
end
function sendReady(a,b)
g.network:sendMsg("worldteam.ready",
function(c,d)
a:onReady(c,d,b)
end)
end
function onReady(a,b,c,d)
if(b["ret"]=="ok")then
local e=a.teamInfo:getMyMember()
e["isReady"]=1
if(d)then
d()
end
elseif b["ret"]=="teamChange"then
end
end
function sendCancelReady(a,b)
g.network:sendMsg("worldteam.cancelReady",
function(c,d)
a:onCancelReady(c,d,b)
end)
end
function onCancelReady(a,b,c,d)
if(b["ret"]=="ok")then
local e=a.teamInfo:getMyMember()
e["isReady"]=0
if(d)then
d()
end
end
end
function sendQuit(a,b)
g.network:sendMsg("worldteam.quit",
function(c,d)
a:onQuit(c,d,b)
end)
end
function onQuit(a,b,c,d)
a.teamInfo=nil
if(d)then
d()
end
end
function sendStart(a,b)
if(a.worldTeamInfo:isInAttackTime()==false)then
g.alertSuspend:showAlert(lang("world_team_21"))
return
end
if(a.teamInfo:isCanSendStart(true)==false)then
return
end
if(a.teamInfo:isAllMemberNpc2()and a.worldTeamInfo:getCurrentRewardNum()<=0)then
g.alertSuspend:showAlert(lang("translate_1835"))
return
end
g.network:sendMsg("worldteam.start",
function(c,d)
a:onStart(c,d,b)
end)
end
function onStart(a,b,c,d)
if(d)then
d(b["ret"])
end
end
function sendStop(a,b)
if(a.teamInfo:isLeader()==false)then
return
end
g.network:sendMsg("worldteam.stop",
function(c,d)
a:onStop(c,d,b)
end)
end
_B(_M,"onStop",103)
function sendAdjust(a,b,c,d)
if(a.teamInfo:isLeader()==false)then
return
end
if(b==c)then
return
end
g.network:sendMsg("worldteam.adjust",
function(b,c)
a:onAdjust(b,c,d)
end,{b,c})
end
_B(_M,"onAdjust",3286)
function sendKick(a,b,c)
if(a.teamInfo:isLeader()==false)then
return
end
local d=a.teamInfo:getMemberByIndex(b)
if(d and d["extra"]["isNpc"]==2)then
g.alertSuspend:showAlert(lang("translate_1836"))
return
end
g.network:sendMsg("worldteam.kick",
function(b,d)
a:onKick(b,d,c)
end,{b})
end
_B(_M,"onKick",3286,"sendGetFightNumReward",2,"onGetFightNumReward",2)
function onMatchTimeOut(a)sendNotification(g.noteConst.WORLD_TEAM_MATCH_TIME_OUT)end end)
_R("game/modules/worldTeam/WorldTeamRankPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
TabButtonList=_RU"TabButtonList"
WorldTeamRewardUIAdapter=_RM"worldTeam.component.rank.WorldTeamRewardUIAdapter"
WorldTeamTitleUIAdapter=_RM"worldTeam.component.rank.WorldTeamTitleUIAdapter"
WorldTeamRankUIAdapter=_RM"worldTeam.component.rank.WorldTeamRankUIAdapter"
PAGE_REWARD=1
PAGE_TITLE=2
PAGE_RANK=3
adapterMap={}
adapterMap[PAGE_REWARD]=WorldTeamRewardUIAdapter
adapterMap[PAGE_TITLE]=WorldTeamTitleUIAdapter
adapterMap[PAGE_RANK]=WorldTeamRankUIAdapter
function ctor(a,b,c)
super.ctor(a)
a.adapterInsMap={}
a.proxy=WorldTeamProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_rank")
a:addWidget(a.panel)
a:initTabButtons(1)
end
function initTabButtons(a,b)
local c=a.panel:getUIByName("Button_reward")
local d=a.panel:getUIByName("Button_title")
local e=a.panel:getUIByName("Button_rank")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local f={c,d,e}
a.btnList=f
local g={}
g[c]=function()a:_tabBtnsHandler(1)end
g[d]=function()a:_tabBtnsHandler(2)end
g[e]=function()a:_tabBtnsHandler(3)end
a.tabButtons:setButtons(g)
a.tabButtons:setDefaultSelect(f[b])
a.tabButtons:setBtnList(f)
a:showUIAdapter(b)
end
function _tabBtnsHandler(a,b)a:showUIAdapter(b)end
_B(_M,"showUIAdapter",5126)
function getUIAdapter(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
a.panel:addChild(c.panel)
end
c.panel:setVisible(true)
return c
end
function clear(a)a.uiAdapter=nil end
function getName(a)return g.panelNameConst.worldTeamRankPanel end end)
_R("game/modules/worldTeam/WorldTeamRewardNumTipPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
function ctor(a,b,c)
super.ctor(a)
a.args=c
a.proxy=WorldTeamProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_tips")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_reward1=a.panel:getUIByName("Image_reward1")
a.label_teamCoin_win=a.panel:getUIByName("Label_teamCoin_win")
a.label_teamPoint_win=a.panel:getUIByName("Label_teamPoint_win")
a.image_reward3=a.panel:getUIByName("Image_reward3")
a.label_teamCoin_lose=a.panel:getUIByName("Label_teamCoin_lose")
a.label_teamPoint_lose=a.panel:getUIByName("Label_teamPoint_lose")
local b=a.proxy.worldTeamConfig
a.image_reward1:loadTexture(g.priceIconFactory:getPriceIconPath(b["winRewardNum"][1][1],6))
a.image_reward3:loadTexture(g.priceIconFactory:getPriceIconPath(b["loseRewardNum"][1][1],6))
a.label_teamCoin_win:setText(b["winRewardNum"][1][3])
a.label_teamPoint_win:setText(b["winRewardNum"][2][3])
a.label_teamCoin_lose:setText(b["loseRewardNum"][1][3])
a.label_teamPoint_lose:setText(b["loseRewardNum"][2][3])
a.panel:getUIByName("Button_buyNum"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.panel:getUIByName("Button_goOn"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function createEventTable(a)
local b={}
b["Button_buyNum"]=function()a:onButtonBuyNum()end
b["Button_goOn"]=function()a:onButtonGoOn()end
return b
end
function createTabSound(a)
local b={}
b["Button_buyNum"]=2
b["Button_goOn"]=2
return b
end
function onButtonBuyNum(a)
local b=nil
local c=nil
if a.args then
b=a.args["buy_call"]
c=a.args["cancel_call"]
end
local d=a.proxy.teamInfo:getMyMember()
local e=nil
if(d["isLeader"]==1 and a.args and a.args["callback"])then
e=a.args["callback"]
end
g.moduleManager.open(g.panelNameConst.worldTeamBuyRewardNumPanel,{buy_call=b,cancel_call=c,callback=e})
a:close()
end
function onButtonGoOn(a)
if(a.proxy.worldTeamInfo:getCurrentNoRewardNum()<=0)then
g.alertSuspend:showAlert(string.format(lang("translate_970"),a.proxy.worldTeamInfo["no_reward_num_total"],a.proxy.worldTeamInfo["no_reward_num"]))
return
end
if(a.args and a.args["callback"])then
a.args["callback"]()
end
a:close()
end
function getName(a)return g.panelNameConst.worldTeamRewardNumTipPanel end end)
_R("game/modules/worldTeam/WorldTeamRoomPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
TeamMemberSlot=_RM"worldTeam.drag.TeamMemberSlot"
TeamDragManager=_RM"worldTeam.drag.TeamDragManager"
WorldTeamInviteProxy=_RM"worldTeam.WorldTeamInviteProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=WorldTeamProxy:ins()
a.source_init=0
a.timeId=-1
a.ready_timeId=-1
a.bAutoStart=false
a.bAutoReady=false
a.proxy.is_auto_ready=a.bAutoReady
a:regNote()
a:loadRes()
a:initLayout()
a:updateIsAllowView()
a:updateTeamMember()
a:setIsLeader(a.proxy.teamInfo:isLeader())
a:onUpdateRewardNum()
a:panelReady()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_room")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:setTouchEnabled(true)
a.button_ready=a.panel:getUIByName("Button_ready")
a.button_start=a.panel:getUIByName("Button_start")
a.button_invite=a.panel:getUIByName("Button_invite")
a.image_choose2=a.panel:getUIByName("Image_choose2")
a.image_gou1=a.panel:getUIByName("Image_gou1")
a.image_gou2=a.panel:getUIByName("Image_gou2")
a.image_choose3=a.panel:getUIByName("Image_choose3")
a.image_gou3=a.panel:getUIByName("Image_gou3")
a.image_choose4=a.panel:getUIByName("Image_choose4")
a.image_gou4=a.panel:getUIByName("Image_gou4")
a.label_teamAdd_num=a.panel:getUIByName("Label_teamAdd_num")
a.label_team_point=a.panel:getUIByName("Label_team_point")
a.label_team_coin=a.panel:getUIByName("Label_team_coin")
a.panel_1=a.panel:getUIByName("Panel_order1")
a.panel_2=a.panel:getUIByName("Panel_order2")
a.panel_3=a.panel:getUIByName("Panel_order3")
a.panel_4=a.panel:getUIByName("Panel_order4")
a.panel_5=a.panel:getUIByName("Panel_order5")
a.label_leftTimes=a.panel:getUIByName("Label_leftTimes")
a.image_red=a.panel:getUIByName("Image_red")
a.image_red:setVisible(WorldTeamInviteProxy:ins().is_show_main_btn)
a.label_des1=a.panel:getUIByName("Label_des1")
a.label_30miao=a.panel:getUIByName("Label_30miao")
a.label_des1:setVisible(false)
a.label_30miao:setVisible(false)
a.label_des2=a.panel:getUIByName("Label_des2")
a.label_5miao=a.panel:getUIByName("Label_5miao")
a.label_des2:setVisible(false)
a.label_5miao:setVisible(false)
a:initTeamMemberView()
a:setLabelStroke()
a.label_team_point:setText(a.proxy.worldTeamInfo["point"])
a.label_team_coin:setText(g.mainData.userdata.world_team_coin)
a.image_gou1:setVisible(a.proxy.is_can_chat)
a.image_gou3:setVisible(a.bAutoStart)
a.image_team_coin=a.panel:getUIByName("Image_team_coin")
a.image_team_coin:loadTexture(g.priceIconFactory:getPriceIconPath(29,6))
end
function setLabelStroke(a)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_choose1"),"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_choose2"),"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_choose3"),"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_choose4"),"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_shunxu1"),"1a6e00")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_shunxu2"),"1a6e00")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_shunxu3"),"1a6e00")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_shunxu4"),"1a6e00")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_shunxu5"),"1a6e00")
a.panel:getUIByName("Button_start"):enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)
a.panel:getUIByName("Button_ready"):enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)
a.panel:getUIByName("Button_start"):setTitleOffsetPosition(ccp(0,5))
a.panel:getUIByName("Button_ready"):setTitleOffsetPosition(ccp(0,5))
end
function initTeamMemberView(a)
TeamDragManager:ins():clearSlotList()
a.slot_list={}
for b=1,5 do
local c=TeamMemberSlot:new()
c:regUI(a.panel:getUIByName("Panel_order"..b))
c:regImagePlus(a.panel:getUIByName("Image_add"..b))
c:setIndex(b)
a.slot_list[b]=c
end
end
_B(_M,"loadRes",619,"removeRes",628)
function regNote(a)
regNotification(g.noteConst.WORLD_TEAM_KICK_OK,a.onPushKick,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_JOIN,a.onPushJoin,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_QUIT,a.onPushQuit,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_READY,a.onPushReady,a)
regNotification(g.noteConst.WORLD_TEAM_UPDATE_REWARD_NUM,a.onUpdateRewardNum,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_INVITE,a.onPushInvite,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_CHAT,a.onPushChat,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_CHANGE_LEADER,a.onPushChangeLeader,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_START_MATCH,a.onPushStartMatch,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_DONE_BATTLE,a.onPushDoneBattle,a)
regNotification(g.noteConst.WORLD_TEAM_MATCH_TIME_OUT,a.onMatchTimeOut,a)
regNotification(g.noteConst.WORLD_TEAM_MATCH_CHECK_AUTO_BATTLE,a.checkAutoBattle,a)
end
function removeNote(a)
removeNotification(g.noteConst.WORLD_TEAM_KICK_OK,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_JOIN,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_QUIT,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_READY,a)
removeNotification(g.noteConst.WORLD_TEAM_UPDATE_REWARD_NUM,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_INVITE,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_CHAT,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_CHANGE_LEADER,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_START_MATCH,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_DONE_BATTLE,a)
removeNotification(g.noteConst.WORLD_TEAM_MATCH_TIME_OUT,a)
removeNotification(g.noteConst.WORLD_TEAM_MATCH_CHECK_AUTO_BATTLE,a)
end
function onMatchTimeOut(a)a:showLeaderCountdown()end
function onPushDoneBattle(a)
a.label_team_point:setText(a.proxy.worldTeamInfo["point"])
a.label_team_coin:setText(g.mainData.userdata.world_team_coin)
a:onUpdateRewardNum()
a:updateTeamMemberReady()
a:updateButtonReady()
a.enter_fight=true
end
function onPushStartMatch(a)
a:hideLeaderCountdown()
g.moduleManager.open(g.panelNameConst.worldTeamStartMatchPanel)
end
function onPushChangeLeader(a,b)
if(b["data"]==true)then
a:close()
else
a:updateIsAllowView()
a:updateTeamMember()
a:setIsLeader(a.proxy.teamInfo:isLeader())
end
end
function onPushChat(a,b)
local c=b["data"]
local d=c["index"]+1
local e=a.slot_list[d].view
if(e)then
e:showChat(c["index"],c["msg"])
end
end
function onPushInvite(a)a.image_red:setVisible(true)end
function onPushQuit(a)
a:updateIsAllowView()
a:updateTeamMember()
a:setIsLeader(a.proxy.teamInfo:isLeader())
end
function onPushJoin(a,b)
AudioEngine.playEffectByID(1000026)
a:updateTeamMember()
local c=b["data"]
if(c)then
for d,e in pairs(c)do
local f=d+1
a.slot_list[f]:playEffect()
end
end
end
function onPushReady(a)a:updateTeamMemberReady()a:checkAutoBattle()end
function onPushKick(a,b)
if(b["data"]==true)then
a:close()
else
a:updateTeamMember()
end
end
function updateButtonReady(a)
local b=a.proxy.teamInfo:getMyMember()
if(b["isLeader"]==0)then
if(b["isReady"]==0)then
a.button_ready:setTitleText(lang("world_team_28"))
elseif(b["isReady"]==1)then
a.button_ready:setTitleText(lang("world_team_29"))
end
end
end
function setIsLeader(a,b)
a.button_ready:setVisible(not b)
a.button_start:setVisible(b)
a.button_invite:setVisible(b)
a.image_choose2:setVisible(b)
a.image_choose3:setVisible(b)
a.image_choose4:setVisible(not b)
if not b then
a.image_gou4:setVisible(a.bAutoReady)
end
a:updateButtonReady()
if(b)then
a:closeReadyTimer()
end
end
function updateTeamMember(a)
for b=1,5 do
a.slot_list[b]:setMemberInfo(nil)
end
for c,d in pairs(a.proxy.teamInfo.members)do
local e=d["index"]+1
a.slot_list[e]:setMemberInfo(d)
end
a.label_teamAdd_num:setText(string.format("%s%%",a.proxy:getTeamRewardAdd()/100))
a:showLeaderCountdown()
a:checkAutoBattle()
end
function updateTeamMemberReady(a)
for b=1,5 do
local c=a.slot_list[b].view
if(c)then
c:updateReady()
end
end
a:showLeaderCountdown()
end
function updateIsAllowView(a)local b=a.proxy.teamInfo:isAllow()a.image_gou2:setVisible(b)end
_B(_M,"onUpdateRewardNum",1658)
function createEventTable(a)
local b={}
b["Button_leave"]=function()a:onButtonLeave()end
b["Button_close"]=function()a:onButtonLeave()end
b["Button_invite"]=function()a:onButtonOneKeyInvite()end
b["Image_choose1"]=function()a:onImageChoose1()end
b["Image_choose2"]=function()a:onImageChoose2()end
b["Image_choose3"]=function()a:onImageChoose3()end
b["Image_choose4"]=function()a:onImageChoose4()end
b["Image_add1"]=function()a:onImageAdd()end
b["Image_add2"]=function()a:onImageAdd()end
b["Image_add3"]=function()a:onImageAdd()end
b["Image_add4"]=function()a:onImageAdd()end
b["Image_add5"]=function()a:onImageAdd()end
b["Button_ready"]=function()a:onButtonReady()end
b["Button_plus"]=function()a:onButtonPlus()end
b["Button_team_message"]=function()a:onButtonTeamMsg()end
b["Button_chat"]=function()a:onButtonChat()end
b["Button_help"]=function()a:onButtonHelp()end
b["Button_buzhen"]=function()a:onButtonBuzhen()end
b["Button_shuoming"]=function()a:onButtonShuoming()end
b["Button_start"]=function()a:onButtonStart()end
b["Button_shop"]=function()a:onButtonShop()end
b["Button_rankList"]=function()a:onButtonRankList()end
b["Image_title"]=function()a:onButtonTitle()end
b["Button_danmu"]=function()a:onButtonDanmu()end
return b
end
function createTabSound(a)
local b={}
b["Button_leave"]=2
b["Button_close"]=4
b["Button_invite"]=2
b["Image_choose1"]=65
b["Image_choose2"]=65
b["Image_add1"]=2
b["Image_add2"]=2
b["Image_add3"]=2
b["Image_add4"]=2
b["Image_add5"]=2
b["Button_ready"]=2
b["Button_plus"]=58
b["Button_team_message"]=2
b["Button_chat"]=2
b["Button_help"]=2
b["Button_buzhen"]=2
b["Button_shuoming"]=2
b["Button_start"]=2
b["Button_shop"]=37
b["Button_rankList"]=48
b["Button_danmu"]=2
return b
end
_B(_M,"onButtonDanmu",1123)
function onButtonTitle(a)
a.source_init=a.source_init+1
if(a.source_init>=100)then
sendNotification(g.noteConst.NOTE_SOURCE_INIT)
a.source_init=0
end
end
_B(_M,"onButtonRankList",1661,"onGetRankListOk",1190,"onButtonShop",1193)
function onButtonStart(a)
local b=function(b)a:onStartResponse(b)end
if(a.proxy.worldTeamInfo:getCurrentRewardNum()>0)then
a.proxy:sendStart(b)
else
g.moduleManager.open(g.panelNameConst.worldTeamRewardNumTipPanel,{callback=function()
a.proxy:sendStart(b)
end})
end
end
function onStartResponse(a,b)
if(b=="no_team")then
local c=function()
a.proxy.teamInfo=nil
a:close()
end
g.moduleManager.open(g.panelNameConst.worldTeamLogoffPanel,{cb=c})
end
end
_B(_M,"onButtonShuoming",1414,"onButtonBuzhen",1144)
function onButtonHelp(a)g.moduleManager.open(g.panelNameConst.worldTeamBonusPanel)end
function onButtonChat(a)
if(a.proxy.is_can_chat==false)then
g.alertSuspend:showAlert(lang("world_team_30"))
return
end
g.moduleManager.open(g.panelNameConst.worldTeamChatPanel)
end
function onButtonTeamMsg(a)
a.image_red:setVisible(false)
g.moduleManager.open(g.panelNameConst.worldTeamInfoPanel)
end
_B(_M,"onButtonPlus",6724)
function onButtonReady(a)
local b=a.proxy.teamInfo:getMyMember()
local c=function()
if(b["isReady"]==1)then
AudioEngine.playEffectByID(504)
a:closeReadyTimer()
end
a:updateTeamMemberReady()
a:updateButtonReady()
end
if(b["isLeader"]==0)then
if(b["isReady"]==0)then
if(a.proxy.worldTeamInfo:getCurrentRewardNum()>0)then
a.proxy:sendReady(c)
else
local d=function()
a.proxy:sendReady(c)
end
local e=function()
if a.bAutoReady then
a:cancelAutoReady()
a.image_gou4:setVisible(a.bAutoReady)
end
end
g.moduleManager.open(g.panelNameConst.worldTeamRewardNumTipPanel,{callback=function()a.proxy:sendReady(c)
end,buy_call=d,cancel_call=e})
end
elseif(b["isReady"]==1)then
a.proxy:sendCancelReady(c)
a.bAutoReady=false
a.proxy.is_auto_ready=a.bAutoReady
a.image_gou4:setVisible(a.bAutoReady)
a:cancelAutoReady()
end
end
end
function onButtonLeave(a)
local b={sureCb=function()a.proxy:sendQuit(function()a:close()end)end,tip1=lang("world_team_32"),
title=lang("world_team_33"),cancelBtnText=lang("world_team_34"),sureBtnText=lang("world_team_35"),isBlackBg=false}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,b)
end
function onButtonOneKeyInvite(a)
a.proxy:sendOneKeyInvite(function(b)a:onOneKeyInviteOk(b)end)
end
function onOneKeyInviteOk(a,b)
AudioEngine.playEffectByID(502)
a:updateTeamMember()
for c,d in pairs(b)do
local e=c+1
a.slot_list[e]:playEffect()
end
end
function onImageChoose1(a)
a.proxy.is_can_chat=not a.proxy.is_can_chat
a.image_gou1:setVisible(a.proxy.is_can_chat)
end
function onImageChoose2(a)a.proxy:sendSetOpenStatus(function()a:onSetOpenStatusOk()end)end
function onImageChoose3(a)
a.bAutoStart=not a.bAutoStart
a.proxy.is_auto_ready=a.bAutoStart
a.image_gou3:setVisible(a.bAutoStart)
a:checkAutoBattle()
end
function onImageChoose4(a)
a.bAutoReady=not a.bAutoReady
a.proxy.is_auto_ready=a.bAutoReady
a.image_gou4:setVisible(a.bAutoReady)
if a.bAutoReady then
a:startReadyTimer()
else
a:cancelAutoReady()
end
end
function startReadyTimer(a)
local b=a.proxy.teamInfo:getMyMember()
if(b["isReady"]==1)then
return
end
a.ready_second=5
local c=function()
a.ready_second=a.ready_second-1
a.label_5miao:setText(a.ready_second..lang("world_team_36"))
end
local d=function()
a:onButtonReady()
a:closeReadyTimer()
end
a.label_des2:setVisible(true)
a.label_5miao:setVisible(true)
a.ready_timeId=g.timerManager:addTimer(1,c,d,a.ready_second)
a.label_5miao:setText(a.ready_second..lang("world_team_36"))
end
function cancelAutoReady(a)
a.bAutoReady=false
a.proxy.is_auto_ready=a.bAutoReady
a:closeReadyTimer()
end
function closeReadyTimer(a)
a.label_5miao:setVisible(false)
a.label_des2:setVisible(false)
if a.ready_timeId~=-1 then
a.ready_timeId=g.timerManager:removeTimer(a.ready_timeId)
end
a.ready_timeId=-1
end
function checkAutoBattle(a)
if a.bAutoStart and not a.proxy.autoStartLock then
if a.proxy.teamInfo:isCanSendStart(false)then
a:onButtonStart()
end
end
end
function onSetOpenStatusOk(a)a:updateIsAllowView()end
function onImageAdd(a)a.proxy:sendGetOnlineFriend(function(b)a:onGetOnlineFriendOk(b)end)end
function onGetOnlineFriendOk(a,b)
g.moduleManager.open(g.panelNameConst.worldTeamInvitePanel,b)
end
function hideLeaderCountdown(a)
a.label_des1:setVisible(false)
a.label_30miao:setVisible(false)
a:closeTimer()
end
function showLeaderCountdown(a)
local b=a.proxy.teamInfo:isShowLeaderCountDown()
a.label_des1:setVisible(b)
a.label_30miao:setVisible(b)
a:closeTimer()
if(b)then
a:startTimer()
end
end
function startTimer(a)
a.second=30
a.label_30miao:setText(a.second..lang("world_team_36"))
local b=function()a:onTime()end
a.timeId=g.timerManager:addTimer(1,b)
end
function onTime(a)
a.second=a.second-1
a.label_30miao:setText(a.second..lang("world_team_36"))
if(a.second<1)then
a:closeTimer()
end
end
_B(_M,"closeTimer",3594)
function clear(a)
a.proxy.is_auto_ready=false
a:closeReadyTimer()
a:closeTimer()
a:removeNote()
a:removeRes()
end
function backPanel(a)
super.backPanel(a)
if a.enter_fight then
if a.bAutoReady then
a:startReadyTimer()
end
end
a.enter_fight=false
end
function getName(a)return g.panelNameConst.worldTeamRoomPanel end end)
_R("game/modules/worldTeam/WorldTeamScene",function()return function(...)
module(...,seeall("ui.BaseScene"),package.seeall)WorldTeamProxy=require("game.modules.worldTeam.WorldTeamProxy")
LihuiSprite=require("ui.lihui.LihuiSprite")BarrageProxy=require("game.modules.barrage.BarrageProxy"):ins()
WorldTeamInviteProxy=require("game.modules.worldTeam.WorldTeamInviteProxy")
function enterShow(self,args)self.proxy=WorldTeamProxy:ins()self.proxy:checkDataAvialable(function()self:sendGetWorldTeamInfo()end)
end function sendGetWorldTeamInfo(self)self.proxy:sendGetWorldTeamInfo(function()self:onGetWorldTeamInfo()end)
end function onGetWorldTeamInfo(self)self:dataReady()if(self.proxy.teamInfo)then g.moduleManager.open(g.panelNameConst.worldTeamRoomPanel)
end end function clear(self)self:removeNote()self:clearLihui()end
function dataReady(self,args)BarrageProxy:enterRoom(1,function()end,true)self:regNote()self:initLayout()
self:addLihui()self:update()self:sceneReady()end
function initLayout(self)self.scene=g.baseJsonUI:new("UI_world_team_main")self:addWidget(self.scene)self.scene:addEvent(self:createEventTable())
self.scene:addTouchBeginSoundMap(self:createTabSound())self.panel_hero=self.scene:getUIByName("Panel_hero")
self.label_leftTimes=self.scene:getUIByName("Label_leftTimes")self.label_team_point=self.scene:getUIByName("Label_team_point")
self.label_team_coin=self.scene:getUIByName("Label_team_coin")self.label_title=self.scene:getUIByName("Label_title")
self.label_rank=self.scene:getUIByName("Label_rank")self.image_reward1=self.scene:getUIByName("Image_reward1")
self.image_reward2=self.scene:getUIByName("Image_reward2")self.label_reward1=self.scene:getUIByName("Label_reward1")
self.label_reward2=self.scene:getUIByName("Label_reward2")self.label_targetRank=self.scene:getUIByName("Label_targetRank")
self.image_targetReward1=self.scene:getUIByName("Image_targetReward1")self.image_targetReward2=self.scene:getUIByName("Image_targetReward2")
self.label_targetReward1=self.scene:getUIByName("Label_targetReward1")self.label_targetReward2=self.scene:getUIByName("Label_targetReward2")
self.image_team_coin=self.scene:getUIByName("Image_team_coin")self.image_team_coin:loadTexture(g.priceIconFactory:getPriceIconPath(29,6))
self.image_team_red=self.scene:getUIByName("Image_team_red")self.image_team_red:setVisible(WorldTeamInviteProxy:ins().is_show_main_btn)
self:setLabelStroke()end function setLabelStroke(self)g.util.addLabelStrokeHex(self.scene:getUIByName("Label_title"),"000000")
g.util.addLabelStrokeHex(self.scene:getUIByName("Label_create"),"000000")g.util.addLabelStrokeHex(self.scene:getUIByName("Label_match_des"),"000000")
g.util.addLabelStrokeHex(self.scene:getUIByName("Label_top_des"),"4d0000")g.util.addLabelStrokeHex(self.scene:getUIByName("Label_top_des_1"),"4d0000")
g.util.addLabelStrokeHex(self.scene:getUIByName("Label_top_des_0"),"4d0000")self.scene:getUIByName("Button_create"):enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)
self.scene:getUIByName("Button_match"):enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)self.scene:getUIByName("Button_create"):setTitleOffsetPosition(ccp(0,3))
self.scene:getUIByName("Button_match"):setTitleOffsetPosition(ccp(0,3))end
function addLihui(self)local dress_id=tonumber(g.mainData.userdata.dress_id)local record=(dress_id and dress_id>0)and g.databaseManager.fashionReader:getRowById(dress_id)or nil
local id=record and record["lihui_id"]and record["lihui_id"][g.mainData.userdata.sex]if not id then local hero_reader=g.databaseManager.heroReader:getInfoById(g.mainData.userdata.utid)
id=hero_reader and hero_reader["lh_id"]end self:clearLihui()if(id)then self.armature=LihuiSprite:new()
self.armature:setId(id)self.armature:setScale(0.9)self.panel_hero:addChild(self.armature)end end
function clearLihui(self)if(self.armature)then self.armature:dispose()if self.armature:getParent()then
self.armature:removeFromParentAndCleanup(true)end self.armature=nil end end
function update(self)self.label_leftTimes:setText(self.proxy.worldTeamInfo:getCurrentRewardNum())self.label_team_point:setText(self.proxy.worldTeamInfo["point"])
self.label_team_coin:setText(g.mainData.userdata.world_team_coin)self.label_title:setText(self.proxy.worldTeamInfo:getTitleName())
self.label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(self.proxy.worldTeamInfo.record_title["title_quality"])))
local reward_target=self.proxy:getTargetReward(self.proxy.worldTeamInfo["rank"])self.label_targetRank:setText(reward_target["rank"][2])
self:updateRewardShow(self.image_targetReward1,self.image_targetReward2,self.label_targetReward1,self.label_targetReward2,reward_target["gift_reward"])
if(self.proxy.worldTeamInfo["rank"]>0)then self.label_rank:setText(self.proxy.worldTeamInfo["rank"])local reward_current=self.proxy:getCurrentReward(self.proxy.worldTeamInfo["rank"])
self:updateRewardShow(self.image_reward1,self.image_reward2,self.label_reward1,self.label_reward2,reward_current["gift_reward"])
else self.label_rank:setText(lang("world_team_2"))self.image_reward1:loadTexture(g.priceIconFactory:getPriceIconPath(reward_target["gift_reward"][1][1],6))
self.image_reward2:loadTexture(g.priceIconFactory:getPriceIconPath(reward_target["gift_reward"][2][1],6))
self.label_reward1:setText("0")self.label_reward2:setText("0")end end
function updateRewardShow(self,image1,image2,label1,label2,reward)image1:loadTexture(g.priceIconFactory:getPriceIconPath(reward[1][1],6))
image2:loadTexture(g.priceIconFactory:getPriceIconPath(reward[2][1],6))label1:setText(g.util.dealNumToWanStr(reward[1][3]))
label2:setText(g.util.dealNumToWanStr(reward[2][3]))end
function createEventTable(self)local t={}t["Button_close"]=function()self:back()end t["Button_create"]=function()self:onButtonCreate()end
t["Button_match"]=function()self:onButtonMatch()end t["Button_rankList"]=function()self:onButtonRankList()end
t["Button_team_message"]=function()self:onButtonTeamMessage()end t["Button_plus"]=function()self:onButtonPlus()end
t["Button_formation"]=function()self:onButtonIntroduction()end t["Button_shop"]=function()self:onButtonShop()end
t["Button_danmu"]=function()self:onButtonDanmu()end return t end
function createTabSound(self)local t={}t["Button_close"]=4 t["Button_create"]=2 t["Button_match"]=2 t["Button_rankList"]=48
t["Button_team_message"]=2 t["Button_plus"]=58 t["Button_formation"]=2 t["Button_shop"]=37 t["Button_danmu"]=2
return t end function onButtonDanmu(self)g.moduleManager.open(g.panelNameConst.barragePanel)end
function onButtonShop(self)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_HONOUR)end
function onButtonIntroduction(self)g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,6)end
function onButtonPlus(self)local restBuyNum=self.proxy.worldTeamInfo:getRestBuyNum()if(restBuyNum<=0)then
local cb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local tb={cancelCb=nil,sureCb=cb,
tip1=nil,tip2=lang("world_team_31"),}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,tb)return
end g.moduleManager.open(g.panelNameConst.worldTeamBuyRewardNumPanel)end
function onButtonTeamMessage(self)self.image_team_red:setVisible(false)g.moduleManager.open(g.panelNameConst.worldTeamInfoPanel)
end function onButtonRankList(self)self.proxy:sendGetRankList(function()self:onGetRankListOk()end)end
function onGetRankListOk(self)g.moduleManager.open(g.panelNameConst.worldTeamRankPanel)end
function onButtonCreate(self)self.proxy:sendCreateTeam(function()self:onCreatOk()end)end
function onCreatOk(self)g.moduleManager.open(g.panelNameConst.worldTeamRoomPanel)end
function onButtonMatch(self)if(not self.proxy:isInDoubleRewardTime())then g.alertSuspend:showAlert(lang("translate_1838"))
return end self.proxy:sendMatchTeam(nil,function(ret)self:onMatchOk(ret)end)end
function onMatchOk(self,ret)if(ret=="ok")then g.moduleManager.open(g.panelNameConst.worldTeamRoomPanel)
end end function regNote(self)regNotification(g.noteConst.WORLD_TEAM_UPDATE_REWARD_NUM,self.onUpdateRewardNum,self)
regNotification(g.noteConst.WORLD_TEAM_PUSH_INVITE,self.onPushInvite,self)regNotification(g.noteConst.WORLD_TEAM_PUSH_DONE_BATTLE,self.onPushDoneBattle,self)
end function removeNote(self)removeNotification(g.noteConst.WORLD_TEAM_UPDATE_REWARD_NUM,self)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_INVITE,self)removeNotification(g.noteConst.WORLD_TEAM_PUSH_DONE_BATTLE,self)
end function onPushDoneBattle(self)self.label_team_point:setText(self.proxy.worldTeamInfo["point"])self.label_team_coin:setText(g.mainData.userdata.world_team_coin)
self.label_leftTimes:setText(self.proxy.worldTeamInfo:getCurrentRewardNum())end
function onPushInvite(self)self.image_team_red:setVisible(true)end
function onUpdateRewardNum(self)self.label_leftTimes:setText(self.proxy.worldTeamInfo:getCurrentRewardNum())
end function back(self)g.moduleManager.backScene()end
end end,true)
_R("game/modules/worldTeam/WorldTeamStartMatchPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=WorldTeamProxy:ins()
a:regNote()
a:initLayout()
a:startTimer()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_team_match")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_cancel=a.panel:getUIByName("Button_cancel")
a.label_time=a.panel:getUIByName("Label_time")
a.label_des2=a.panel:getUIByName("Label_des2")
a.label_time:setText("0"..lang("world_team_36"))
a.label_des2:setText("...")
a.button_cancel:setVisible(a.proxy.teamInfo:isLeader())
a.panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function createEventTable(a)
local b={}
b["Button_cancel"]=function()a:onButtonCancel()end
return b
end
function createTabSound(a)
local b={}
b["Button_cancel"]=2
return b
end
function onButtonCancel(a)a.proxy:sendStop()end
function startTimer(a)
a.timeId=-1
a.second=0
local b=function()a:onTime()end
a.timeId=g.timerManager:addTimer(1,b)
end
function onTime(a)
a.second=a.second+1
a.label_time:setText(a.second..lang("world_team_36"))
a.label_des2:setText(string.rep(".",3+a.second%4))
if(a.second>60)then
a.proxy:onMatchTimeOut()
a:closeTimer()
a:close()
end
end
_B(_M,"closeTimer",3594)
function getName(a)return g.panelNameConst.worldTeamStartMatchPanel end
function clear(a)a:closeTimer()a:removeNote()end
function regNote(a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_STOP_MATCH,a.onPushStopMatch,a)
regNotification(g.noteConst.WORLD_TEAM_PUSH_DONE_BATTLE,a.onPushStopMatch,a)
end
function removeNote(a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_STOP_MATCH,a)
removeNotification(g.noteConst.WORLD_TEAM_PUSH_DONE_BATTLE,a)
end
_B(_M,"onPushStopMatch",143) end)
_R("game/modules/worldTeam/component/TeamMemberItemView",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)LihuiSprite=require("ui.lihui.LihuiSprite")armature=nil
index=nil member=nil function ctor(self,options,args)super.ctor(self,options,args)self:setSize(CCSize(200,200))
self.armature=nil self.member=nil self:initLayout()end
function initLayout(self)self.ui=g.baseJsonUI:new("UI_world_team_roomItem")self:addChild(self.ui)self.ui:addEvent(self:createEventTable())
self.panel_hero=self.ui:getUIByName("Panel_hero")self.image_bg=self.ui:getUIByName("Image_bg")self.label_name=self.ui:getUIByName("Label_name")
self.label_title=self.ui:getUIByName("Label_title")self.label_zhanli=self.ui:getUIByName("Label_zhanli")
self.image_ready=self.ui:getUIByName("Image_ready")self.image_captain=self.ui:getUIByName("Image_captain")
self.image_chat=self.ui:getUIByName("Image_chat")self.label_chat=self.ui:getUIByName("Label_chat")self.image_ready:setVisible(false)
self.image_captain:setVisible(false)self.image_chat:setVisible(false)g.util.addLabelStrokeHex(self.label_name,"000000")
g.util.addLabelStrokeHex(self.label_title,"000000")end
function createEventTable(self)local t={}return t end
function showChat(self,index,msg)if(self.member and(self.member["index"]==index))then self.image_chat:stopAllActions()
self.image_chat:setVisible(true)self.label_chat:setText(msg)local callback=function()self.image_chat:setVisible(false)
end local arr=CCArray:create()arr:addObject(CCDelayTime:create(3))arr:addObject(CCCallFunc:create(callback))
self.image_chat:runAction(CCSequence:create(arr))end end
function updateReady(self)if(self.member)then self:updateImageCaptainAndReady()end end
function onTouchPanel(self)if(self.member)then local server_id=self.member["extra"]["server_id"]local uid=self.member["extra"]["uid"]
if(g.mainData.userdata.uid==uid and(g.mainData.userdata.server_id==server_id))then g.alertSuspend:showAlert(lang("world_team_6"))
return else g.moduleManager.open(g.panelNameConst.worldTeamMemberPopPanel,{["index"]=self.index,["member"]=self.member})
end end end function setMemberInfo(self,member)self.member=member if(member)then local dress_id=tonumber(member["extra"]["dress_id"])
local record=(dress_id and dress_id>0)and g.databaseManager.fashionReader:getRowById(dress_id)or nil
local heroRow=g.databaseManager.heroReader:getRowById(member["extra"]["utid"])local sex=heroRow["sex"]
local id=(record and record["lihui_id"]and record["lihui_id"][sex])or heroRow["lh_id"]if id then self:addLihui(id)
end self:setVisible(true)self.label_name:setText(member["extra"]["uname"])self.label_zhanli:setText(string.format(lang("world_team_7"),member["fight_force"]))
local record=g.databaseManager.worldTeamTitleReader:getRowById(member["extra"]["team_title"])self.label_title:setText(record["title_name"])
self.label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(record["title_quality"])))self:updateImageCaptainAndReady()
else self:clearLihui()self:setVisible(false)end end
function updateImageCaptainAndReady(self)self.image_captain:setVisible(self.member["isLeader"]==1)if(self.member["isLeader"]==1)then
self.image_ready:setVisible(false)else self.image_ready:setVisible(self.member["isReady"]==1)end end
function addLihui(self,id)self:clearLihui()if(id)then self.armature=LihuiSprite:new()self.armature:setScale(0.55)
self.armature:setId(id)self.panel_hero:addChild(self.armature)end end
function clearLihui(self)if(self.armature)then self.armature:dispose()if self.armature:getParent()then
self.armature:removeFromParentAndCleanup(true)end self.armature=nil end end
function dispose(self)self:clearLihui()end
function createInstance(options)return Layout:create()end
end end,true)
_R("game/modules/worldTeam/component/WorldTeamInfoItem",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
matchCallback=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(600,168))
a.proxy=WorldTeamProxy:ins()
a:init()
end
function init(a)
a.panel=g.baseJsonUI:new("UI_world_team_information_item")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.label_title=a.panel:getUIByName("Label_title")
a.panel:getUIByName("Button_go"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function createEventTable(a)
local b={}
b["Button_go"]=function()a:onButtonGo()end
return b
end
function createTabSound(a)
local b={}
b["Button_go"]=2
return b
end
function onButtonGo(a)
if(a.proxy.teamInfo)then
g.alertSuspend:showAlert(lang("world_team_8"))
return
end
a.proxy:sendMatchTeam(a.data[1],a.matchCallback)
end
function setData(a,b)
a.data=b
a.label_name:setText(b[2])
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b[4]or 1)))
local c=g.databaseManager.worldTeamTitleReader:getRowById(b[5]or 1)
a.label_title:setText(string.format("(%s)",c["title_name"]))
a.label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c["title_quality"])))
end end)
_R("game/modules/worldTeam/component/WorldTeamInviteItem",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
inviteCallback=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(580,130))
a.proxy=WorldTeamProxy:ins()
a:init()
a.headIcon=nil
end
function init(a)
a.panel=g.baseJsonUI:new("UI_world_team_invite_item")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_level=a.panel:getUIByName("Label_level")
a.label_ZhanDouLiNum=a.panel:getUIByName("Label_ZhanDouLiNum")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:getUIByName("Button_invite"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function createEventTable(a)
local b={}
b["Button_invite"]=function()a:onButtonInvite()end
return b
end
function createTabSound(a)
local b={}
b["Button_invite"]=2
return b
end
function onButtonInvite(a)a.proxy:sendInvite(a.data["uid"],a.inviteCallback)end
function setData(a,b)
a.data=b
a.label_name:setText(b["uname"])
a.label_level:setText(b["level"])
a.label_ZhanDouLiNum:setText(b["fight_force"])
a:addHeadIcon()
end
function addHeadIcon(a)
a:removeHeadIcon()
a.headIcon=g.userHeadManager:getUserHead(nil,nil,100,100,a.data["utid"],nil,1,a.data["dress_id"])
a.headIcon:ignoreAnchorPointForPosition(false)
a.headIcon:setAnchorPoint(ccp(0,0))
a.panel_icon:addNode(a.headIcon)
end
_B(_M,"removeHeadIcon",2242) end)
_R("game/modules/worldTeam/component/rank/WorldTeamRankBaseUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=WorldTeamProxy:ins()
a:initLayout()
end
_B(_M,"initLayout",2,"initListView",2)
function cellCreater(a)
local b=a.listView:getCellByCellTypeFromPool("rankItem")
if b==nil then
b=a.cellClass:new()
b:setCellType("rankItem")
b.proxy=a.proxy
end
return b
end end)
_R("game/modules/worldTeam/component/rank/WorldTeamRankItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(755,140))
a:init()
end
function init(a)
a.panel=g.baseJsonUI:new("UI_world_team_rank_item")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_server=a.panel:getUIByName("Label_server")
a.label_jifen=a.panel:getUIByName("Label_jifen")
a.image_ranking=a.panel:getUIByName("Image_ranking")
a.label_ranking=a.panel:getUIByName("Label_ranking")
a.image_lvBg=a.panel:getUIByName("Image_lvBg")
a.image_iconBg=a.panel:getUIByName("Image_iconBg")
a.image_reward1=a.panel:getUIByName("Image_reward1")
a.image_reward2=a.panel:getUIByName("Image_reward2")
a.label_reward1=a.panel:getUIByName("Label_reward1")
a.label_reward2=a.panel:getUIByName("Label_reward2")
a.panel_fightnum=a.panel:getUIByName("Panel_fightnum")
a.image_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc:setText(1000)
a.panel_fightnum:addChild(a.image_fc)
end
function setData(a,b)
a.data=b
a.label_name:setText(b["uname"])
a.label_server:setText(string.format("[s%s]",b["server_id"]%10000))
a.label_jifen:setText(string.format(lang("world_team_1")..":%s",b["point"]))
a.image_fc:setText(b["fight_force"])
local c=b["rank"]
a.image_ranking:setVisible(c<=3)
a.image_lvBg:setVisible(c>3)
if(c==1)then
a.image_ranking:loadTexture("jsonUI/publicSource/icon/public_icon_rank1.png")
elseif(c==2)then
a.image_ranking:loadTexture("jsonUI/publicSource/icon/public_icon_rank2.png")
elseif(c==3)then
a.image_ranking:loadTexture("jsonUI/publicSource/icon/public_icon_rank3.png")
else
a.label_ranking:setText(c)
end
a:addHeadIcon()
local d=a.proxy:getCurrentReward(c)
a.image_reward1:loadTexture(g.priceIconFactory:getPriceIconPath(d["gift_reward"][1][1],6))
a.image_reward2:loadTexture(g.priceIconFactory:getPriceIconPath(d["gift_reward"][2][1],6))
a.label_reward1:setText(g.util.dealNumToWanStr(d["gift_reward"][1][3]))
a.label_reward2:setText(g.util.dealNumToWanStr(d["gift_reward"][2][3]))
end
function addHeadIcon(a)
a:removeHeadIcon()
a.headIcon=g.userHeadManager:getUserHead(nil,nil,100,100,a.data["utid"],nil,1,a.data["dress_id"])
a.headIcon:ignoreAnchorPointForPosition(false)
a.headIcon:setAnchorPoint(ccp(0.5,0.5))
a.image_iconBg:addNode(a.headIcon)
end
_B(_M,"removeHeadIcon",2242) end)
_R("game/modules/worldTeam/component/rank/WorldTeamRankUIAdapter",function(...) module(...,_SM"worldTeam.component.rank.WorldTeamRankBaseUIAdapter",_PS)
WorldTeamRankItem=_RM"worldTeam.component.rank.WorldTeamRankItem"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_rank_listview")
a.label_rankNum=a.panel:getUIByName("Label_rankNum")
a.image_reward1=a.panel:getUIByName("Image_reward1")
a.image_reward2=a.panel:getUIByName("Image_reward2")
a.label_reward1=a.panel:getUIByName("Label_reward1")
a.label_reward2=a.panel:getUIByName("Label_reward2")
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regCellCreater(a.cellCreater,a)
a:initListView()
local b=a.proxy.rankInfo["my_rank"]
if(b>0)then
a.label_rankNum:setText(b)
local c=a.proxy:getCurrentReward(b)
a.image_reward1:loadTexture(g.priceIconFactory:getPriceIconPath(c["gift_reward"][1][1],6))
a.image_reward2:loadTexture(g.priceIconFactory:getPriceIconPath(c["gift_reward"][2][1],6))
a.label_reward1:setText(g.util.dealNumToWanStr(c["gift_reward"][1][3]))
a.label_reward2:setText(g.util.dealNumToWanStr(c["gift_reward"][2][3]))
else
local d=a.proxy:getTargetReward(b)
a.label_rankNum:setText(lang("world_team_2"))
a.image_reward1:loadTexture(g.priceIconFactory:getPriceIconPath(d["gift_reward"][1][1],6))
a.image_reward2:loadTexture(g.priceIconFactory:getPriceIconPath(d["gift_reward"][2][1],6))
a.label_reward1:setText("0")
a.label_reward2:setText("0")
end
end
function initListView(a)
a.cellClass=WorldTeamRankItem
a.listView:regUI(a.panel:getUIByName("ListView_item"),nil,145,0,1,755)
a.listView:resetData(a.proxy.rankInfo["rank_list"])
end end)
_R("game/modules/worldTeam/component/rank/WorldTeamRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(755,168))
a:init()
end
function init(a)
a.panel=g.baseJsonUI:new("UI_world_team_rewardPre_item")
a:addChild(a.panel)
a.label_rank=a.panel:getUIByName("Label_rank")
a.listView=a.panel:getUIByName("ListView_rewards")
end
function setData(a,b)
a.data=b
local c=b["rank"]
if(c[1]==c[2])then
a.label_rank:setText(string.format(lang("world_team_3"),c[1]))
else
a.label_rank:setText(string.format(lang("world_team_4"),c[1],c[2]))
end
a.listView:removeAllItems()
for d,e in ipairs(b["gift_reward"])do
local f=g.priceIconFactory:createIconByTable(e,g.priceTypeConst.TYPE_5,true)
a.listView:pushBackCustomItem(f)
end
end end)
_R("game/modules/worldTeam/component/rank/WorldTeamRewardUIAdapter",function(...) module(...,_SM"worldTeam.component.rank.WorldTeamRankBaseUIAdapter",_PS)
WorldTeamRewardItem=_RM"worldTeam.component.rank.WorldTeamRewardItem"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_reward_listview")
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regCellCreater(a.cellCreater,a)
a:initListView()
a.label_rankNum=a.panel:getUIByName("Label_rankNum")
a.label_rankNum_target=a.panel:getUIByName("Label_rankNum_target")
a.image_reward1=a.panel:getUIByName("Image_reward1")
a.image_reward2=a.panel:getUIByName("Image_reward2")
a.label_reward1=a.panel:getUIByName("Label_reward1")
a.label_reward2=a.panel:getUIByName("Label_reward2")
a.image_targetReward1=a.panel:getUIByName("Image_targetReward1")
a.image_targetReward2=a.panel:getUIByName("Image_targetReward2")
a.label_targetReward1=a.panel:getUIByName("Label_targetReward1")
a.label_targetReward2=a.panel:getUIByName("Label_targetReward2")
local b=a.proxy.rankInfo["my_rank"]
local c=a.proxy:getTargetReward(b)
a.label_rankNum_target:setText(c["rank"][2])
a.image_targetReward1:loadTexture(g.priceIconFactory:getPriceIconPath(c["gift_reward"][1][1],6))
a.image_targetReward2:loadTexture(g.priceIconFactory:getPriceIconPath(c["gift_reward"][2][1],6))
a.label_targetReward1:setText(g.util.dealNumToWanStr(c["gift_reward"][1][3]))
a.label_targetReward2:setText(g.util.dealNumToWanStr(c["gift_reward"][2][3]))
if(b>0)then
a.label_rankNum:setText(b)
local d=a.proxy:getCurrentReward(b)
a.image_reward1:loadTexture(g.priceIconFactory:getPriceIconPath(d["gift_reward"][1][1],6))
a.image_reward2:loadTexture(g.priceIconFactory:getPriceIconPath(d["gift_reward"][2][1],6))
a.label_reward1:setText(g.util.dealNumToWanStr(d["gift_reward"][1][3]))
a.label_reward2:setText(g.util.dealNumToWanStr(d["gift_reward"][2][3]))
else
a.label_rankNum:setText(lang("world_team_2"))
a.image_reward1:loadTexture(g.priceIconFactory:getPriceIconPath(c["gift_reward"][1][1],6))
a.image_reward2:loadTexture(g.priceIconFactory:getPriceIconPath(c["gift_reward"][2][1],6))
a.label_reward1:setText("0")
a.label_reward2:setText("0")
end
end
function initListView(a)
a.cellClass=WorldTeamRewardItem
a.listView:regUI(a.panel:getUIByName("ListView_item"),nil,168,0,1,755)
a.listView:resetData(a.proxy.reward_list)
end end)
_R("game/modules/worldTeam/component/rank/WorldTeamTitleItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(755,135))
a:init()
end
function init(a)
a.panel=g.baseJsonUI:new("UI_world_team_title_item")
a:addChild(a.panel)
a.label_title=a.panel:getUIByName("Label_title")
a.label_affix=a.panel:getUIByName("Label_affix")
a.label_jifen=a.panel:getUIByName("Label_jifen")
a.label_rank=a.panel:getUIByName("Label_rank")
end
function setData(a,b)
a.data=b
a.label_title:setText(b["title_name"])
a.label_affix:setText(b["title_activate_attr_desc"])
a.label_jifen:setText(b["title_need_point"])
a.label_rank:setText(b["title_need_rank"]or lang("world_team_5"))
a.label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["title_quality"])))
end end)
_R("game/modules/worldTeam/component/rank/WorldTeamTitleUIAdapter",function(...) module(...,_SM"worldTeam.component.rank.WorldTeamRankBaseUIAdapter",_PS)
WorldTeamTitleItem=_RM"worldTeam.component.rank.WorldTeamTitleItem"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_team_title_listview")
a.label_title=a.panel:getUIByName("Label_title")
a.label_attr=a.panel:getUIByName("Label_attr")
a.label_target_title=a.panel:getUIByName("Label_target_title")
a.label_attr_target=a.panel:getUIByName("Label_attr_target")
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regCellCreater(a.cellCreater,a)
a:initListView()
end
function initListView(a)
a.cellClass=WorldTeamTitleItem
a.listView:regUI(a.panel:getUIByName("ListView_item"),nil,140,0,1,755)
local b={}
local c=g.databaseManager.worldTeamTitleReader:getAllIds()
local d=#c
for e,f in ipairs(c)do
local h=g.databaseManager.worldTeamTitleReader:getRowById(f)
b[d+1-e]=h
end
a.listView:resetData(b)
local i=d+1-a.proxy.worldTeamInfo["team_title"]
local j=b[i]
local k=b[i-1]or j
a.label_title:setText(j["title_name"])
a.label_attr:setText(j["title_activate_attr_desc"])
a.label_target_title:setText(k["title_name"])
a.label_attr_target:setText(k["title_activate_attr_desc"])
a.label_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j["title_quality"])))
a.label_target_title:setColor(ccc3(g.qualityColourConst.getColourByQualityId(k["title_quality"])))
end end)
_R("game/modules/worldTeam/drag/DragTeamMemberItemView",function(...) module(...,_SM"worldTeam.component.TeamMemberItemView",_PS)
TeamDragManager=_RM"worldTeam.drag.TeamDragManager"
TeamMemberItemView=_RM"worldTeam.component.TeamMemberItemView"
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
_sourceUI=nil
function ctor(a,b)
super.ctor(a,b)
a.proxy=WorldTeamProxy:ins()
a:setTouchEnabled(true)
a:regDrag()
end
_B(_M,"setSourceUI",567)
function regDrag(a)
local b=nil
local c=nil
a:addTouchEventListener(
function(d,e)
if(not a.proxy.teamInfo["isleader"])then
if e==TOUCH_EVENT_ENDED then
a:onTouchPanel()
end
return
end
if e==TOUCH_EVENT_BEGAN then
c=TOUCH_EVENT_BEGAN
AudioEngine.playEffectByID(60)
b=d:convertToNodeSpace(tolua.cast(d:getTouchStartPos(),"CCPoint"))
local f=a:creatDragTemp()
TeamDragManager:ins():setSourceUI(a._sourceUI)
TeamDragManager:ins():addItem(f)
TeamDragManager:ins():moveItem(d:convertToWorldSpace(ccp(0,0)))
TeamDragManager:ins():checkTouchOverSlot()
a:hide(true)
elseif e==TOUCH_EVENT_MOVED then
c=TOUCH_EVENT_MOVED
local g=d:getParent()
local h=tolua.cast(d:getTouchMovePos(),"CCPoint")
local i=ccp(h.x-b.x,h.y-b.y)
TeamDragManager:ins():moveItem(i)
TeamDragManager:ins():checkTouchOverSlot()
elseif e==TOUCH_EVENT_CANCELED then
TeamDragManager:ins():checkTouchOverSlotEnd()
TeamDragManager:ins():removeItem()
a:hide(false)
c=nil
elseif e==TOUCH_EVENT_ENDED then
if(c==TOUCH_EVENT_BEGAN)then
a:onTouchPanel()
elseif(c==TOUCH_EVENT_MOVED)then
local j=tolua.cast(d:getTouchMovePos(),"CCPoint")
local k=tolua.cast(d:getTouchStartPos(),"CCPoint")
a:onTouchMoveEnd(k,j)
end
TeamDragManager:ins():checkTouchOverSlotEnd()
TeamDragManager:ins():removeItem()
a:hide(false)
c=nil
end
end
)
end
_B(_M,"onTouchMoveEnd",5345)
function onTouchPanel(a)
if(a.member)then
AudioEngine.playEffectByID(55)
local b=a.member["extra"]["server_id"]
local c=a.member["extra"]["uid"]
if(g.mainData.userdata.uid==c and(g.mainData.userdata.server_id==b))then
g.alertSuspend:showAlert(lang("world_team_6"))
return
else
g.moduleManager.open(g.panelNameConst.worldTeamMemberPopPanel,{["index"]=a.index,["member"]=a.member})
end
end
end
_B(_M,"hide",745)
function creatDragTemp(a)
local b=TeamMemberItemView:new()
b:setMemberInfo(a.member)
return b
end end)
_R("game/modules/worldTeam/drag/TeamDragManager",function(...) module(...,seeall("lib.Class"),_PS)
_item=nil
_sourceUI=nil
_itemW=0
_itemH=0
_slotList=nil
_ins=nil
_B(_M,"ins",951,"ctor",209,"setSourceUI",567,"addItem",4999,"moveItem",5122,"removeItem",4547,"regSlot",1258,"clearSlotList",209,"checkTouchOverSlotEnd",5151,"checkTouchOverSlot",4159)
function isPointOutRect(a,b)
local c,d=a._item:getPosition()
local e,f=c+a._itemW/2,d+10
local g=e<b[1]or f<b[2]or e>b[3]or f>b[4]
return g
end end)
_R("game/modules/worldTeam/drag/TeamMemberSlot",function(...) module(...,_SU"DragSlot",_PS)
DragTeamMemberItemView=_RM"worldTeam.drag.DragTeamMemberItemView"
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
TeamDragManager=_RM"worldTeam.drag.TeamDragManager"
UIEffectUtil=_RU"UIEffectUtil"
proxy=nil
index=nil
function ctor(a)a.view=nil a.proxy=WorldTeamProxy:ins()end
_B(_M,"setIndex",578,"regUI",6606,"onTouchOver",36)
function onTouchOverEnd(a,b,c)
local d=b["member"]
if(c)then
if(a.member)then
if(d==a.member)then
return
end
local e=a.item
a.proxy:sendAdjust(c.index-1,a.index-1)
else
a.proxy:sendAdjust(c.index-1,a.index-1)
end
end
end
function setMemberInfo(a,b)
a:removeMember()
if(b)then
a.member=b
a.view=DragTeamMemberItemView:new()
a.view:setSourceUI(a)
a.view:setMemberInfo(b)
a.view.index=a.index
a.ui:addChild(a.view)
a.image_plus:setVisible(false)
end
end
function removeMember(a)
a.member=nil
if(a.view)then
a.view:dispose()
a.view:removeFromParentAndCleanup(true)
a.view=nil
end
a.image_plus:setVisible(true)
end
function regImagePlus(a,b)a.image_plus=b end
_B(_M,"playEffect",3540) end)
_R("game/modules/worldTeam/fight/WorldTeamBattleEndPanel",function(...) module(...,_SU"BasePanel",_PS)WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"CopyAccountDto=_RS"copy.CopyAccountDto"LEGION_END_TITLE="copy/zhandoushengliTX_hengfu_guang"LEGION_END="common/juntuanzhandouTX_jiesuan"LEGION_WINEFFECT="common/juntuanzhandouTX_jiesuan_sheng"
function ctor(a,b,c)super.ctor(a)a.dto=c a.proxy=WorldTeamProxy:ins()a:loadRes()a:initLayout()a:setBlackBg()a:initData()a:showEndEffect()AudioEngine.playEffectByID(508)end
function initData(a)if a.dto==nil then return end local b=a.dto.team_win local c=a.dto.team_lose local d=a.dto.winNumMap local e=0 a.uuid_best=nil a.name_best=nil for f,h in pairs(d)do if h>e then e=h a.uuid_best=f end end for i=1,5 do local j=b.members[i]if j then local k=g.databaseManager.heroReader:getRowById(j.extra.utid)local l=k.init_quality a.panel:getUIByName("Label_winName"..i):setText(j.extra.uname)a.panel:getUIByName("Label_winName"..i):setColor(ccc3(g.qualityColourConst.getColourByQualityId(l)))a.panel:getUIByName("Label_winAttack"..i):setText(string.format(lang"world_team_9",d[j.uuid]or 0))local m=a:createHeadIcon(j.extra.utid,j.extra.dress_id,l)a.panel:getUIByName("Panel_winHead"..i):addNode(m)if j.uuid==a.uuid_best then a.name_best=j.extra.uname end end local n=c.members[i]if n then local o=g.databaseManager.heroReader:getRowById(n.extra.utid)local p=o.init_quality a.panel:getUIByName("Label_failName"..i):setText(n.extra.uname)a.panel:getUIByName("Label_failName"..i):setColor(ccc3(g.qualityColourConst.getColourByQualityId(p)))a.panel:getUIByName("Label_failAttack"..i):setText(string.format(lang"world_team_9",d[n.uuid]or 0))local q=a:createHeadIcon(n.extra.utid,n.extra.dress_id,p)a.panel:getUIByName("Panel_failHead"..i):addNode(q)if n.uuid==a.uuid_best then a.name_best=n.extra.uname end end end a.is_win=b.team_id==a.proxy.teamInfo.team_id if b.team_id==a.proxy.teamInfo.team_id then a.panel:getUIByName"Image_word_win":loadTexture"jsonUI/publicSource/word/public_word_wofang3.png"a.panel:getUIByName"Image_word_fail":loadTexture"jsonUI/publicSource/word/public_word_difang3.png"else a.panel:getUIByName"Image_word_win":loadTexture"jsonUI/publicSource/word/public_word_difang3.png"a.panel:getUIByName"Image_word_fail":loadTexture"jsonUI/publicSource/word/public_word_wofang3.png"end end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_world_team_jiesuan"a:addWidget(a.panel)a.img_win=a.panel:getUIByName"Image_bgWin"a.img_lose=a.panel:getUIByName"Image_bgFail"a.img_vs=a.panel:getUIByName"Image_vs"a.panel_texiao2=a.panel:getUIByName"Panel_texiao2"a.panel_win=a.panel:getUIByName"Panel_win"a.panel_lose=a.panel:getUIByName"Panel_fail"for b=1,5 do a["img_win"..b]=a.panel:getUIByName("Image_winBg"..b)a["img_lose"..b]=a.panel:getUIByName("Image_failBg"..b)end a.img_loseEffect=ImageView:create()a.img_loseEffect:loadTexture"jsonUI/uiSource/clanBattle/clanBattle_bai.png"a.img_loseEffect:setAnchorPoint(ccp(0,1))a.panel_lose:addChild(a.img_loseEffect)end
_B(_M,"createHeadIcon",5297)
function clear(a)a:removeRes()end
_B(_M,"loadRes",2921,"removeRes",2923,"showEndEffect",7889)
function _panelMove(a)local b=CCArray:create()b:addObject(CCDelayTime:create(21/60))local c=CCCallFunc:create(function()AudioEngine.playEffectByID(418)end)b:addObject(c)a:runAction(CCSequence:create(b))g.uiEffectUtil:playMoveToThenBack(a.img_win,21,26,-a.img_win:getSize().width,0,2,-22,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose,21,26,a.img_win:getSize().width,0,2,40,0)g.uiEffectUtil:playMoveToThenBack(a.img_win1,30,35,-a.img_win1:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose1,30,35,a.img_lose1:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win2,32,37,-a.img_win2:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose2,32,37,a.img_lose2:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win3,34,39,-a.img_win3:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose3,34,39,a.img_lose3:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win4,36,41,-a.img_win4:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose4,36,41,a.img_lose4:getSize().width,0,2,20,0)g.uiEffectUtil:playMoveToThenBack(a.img_win5,38,43,-a.img_win5:getSize().width,0,2,-20,0)g.uiEffectUtil:playMoveToThenBack(a.img_lose5,38,43,a.img_lose5:getSize().width,0,2,20,0)g.uiEffectUtil:playFadeIn(a.img_vs,44,51)local d=CCArray:create()d:addObject(CCDelayTime:create(56/60))local e=CCCallFunc:create(function()AudioEngine.playEffectByID(415)end)d:addObject(e)a:runAction(CCSequence:create(d))local f="juntuanzhandouTX_jiesuan_sheng"local h=g.uiEffectUtil:playArmature(f,f,ccp(0,0),56,a.panel_win)local i=CCArray:create()i:addObject(CCDelayTime:create(91/60))local j=CCCallFunc:create(function()AudioEngine.playEffectByID(478)end)i:addObject(j)a:runAction(CCSequence:create(i))local k=function()local b=CCArray:create()local c=CCRotateBy:create(6/60,10)local d=CCRotateBy:create(3/60,5)b:addObject(c)b:addObject(d)a.img_loseEffect:runAction(CCSequence:create(b))end g.uiEffectUtil:playFadeIn(a.img_loseEffect,91,101,k)local l=function()a:setBlackBg(true)a:setOutSideClose(true)end g.uiEffectUtil:delayDoCallback(a,143,l)a:setBlackBg(true)a:setOutSideClose(true)local m=function()if not tolua.isnull(a)and a.proxy.is_auto_ready then a:close()end end g.util:performWithDelay(a,m,.8)end
function close(a)a:showRewardPanel()super.close(a)end
function showRewardPanel(a)local b=a.proxy.data_doneBattle local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_WORLD_TEAM c.myInfo={name=a.name_best}c.lessNum=a.proxy.worldTeamInfo:getCurrentRewardNum()c.worldTeamRewardInfoArr={}local d={title=lang"world_team_10",rewardNum=b.point}local e={title=lang"world_team_11",rewardType=g.priceTypeConst.TEAM_COIN,rewardId=0,rewardNum=b.world_team_coin}if b.point_bonus>0 then d.addNum="+"..b.point_bonus d.tips=string.format(lang"world_team_12",b.reward_rate*100)end if b.world_team_coin_bonus>0 then e.addNum="+"..b.world_team_coin_bonus e.tips=string.format(lang"world_team_12",b.reward_rate*100)end table.insert(c.worldTeamRewardInfoArr,e)table.insert(c.worldTeamRewardInfoArr,d)c.backCb=a.dto.callback c.auto_close=a.proxy.is_auto_ready if a.is_win then g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})else g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})end end
function getName(a)return g.panelNameConst.worldTeamBattleEndPanel end end)
_R("game/modules/worldTeam/fight/WorldTeamBattleReportData",function(...) module(...,seeall("game.gamedata.LegionBattleReportData"),_PS)
function getNeedTeamInfoByData(a,b)
local c={}
local d={}
for e,f in pairs(b["members"])do
local g=tonumber(e)
local h={}
local i=f["uuid"]
h["uid"]=i
h["uname"]=f["extra"]["uname"]
h["utid"]=f["extra"]["utid"]
h["pid"]=f["extra"]["pid"]
h["quality"]=f["extra"]["quality"]or 1
h["dress_id"]=f["extra"]["dress_id"]
h["guild_id"]=f["extra"]["guild_id"]
h["fight_force"]=f["fight_force"]
h["vip"]=f["extra"]["vip"]or 1
h["enter_time"]=f["enter_time"]
h["level"]=f["level"]
h["rank"]=g
c[i]=h
local j={}
j["uid"]=i
j["enter_time"]=f["enter_time"]
d[g]=j
end
return c,d
end end)
_R("game/modules/worldTeam/fight/WorldTeamBattleReportProxy",function(...) module(...,_SC"BaseProxy",_PS)
WorldTeamBattleReportData=_RM"worldTeam.fight.WorldTeamBattleReportData"
CITY_ID=1
ROUND=1
_B(_M,"ins",951)
function parseData(a,b)
local c=b["atkRet"]
a._city_id=CITY_ID
a._round=ROUND
a.battleReporteData=WorldTeamBattleReportData:new()
a.battleReporteData:initTeamInfo(a._city_id,a._round,c["attack_team"])
a.battleReporteData:initTeamInfo(a._city_id,a._round,c["defend_team"],true)
a.battleReporteData:setAttackInfo(a._city_id,a._round,c["atkRet"])
a:setFightEndData(c)
end
_B(_M,"setFightEndData",7504,"getCityId",45,"getRound",68,"getMaxFightNum",2970,"getFightEndData",81,"getUserInfoByUid",2885,"getUserInfoByIndex",2884,"getTeamNumber",2313,"getTeamKey",2784,"getStreakNumberByUid",3744,"getStreakData",1589,"getShowStreakRankData",8111,"getAttackInfoByFightNum",3114,"getKillDataByUid",3115) end)
_R("game/modules/worldTeam/fight/WorldTeamBattleReportScene",function(...) module(...,_SM"legionBattle.fight.report.LegionBattleReportScene",_PS)
WorldTeamBattleReportProxy=_RM"worldTeam.fight.WorldTeamBattleReportProxy"
WorldTeamProxy=_RM"worldTeam.WorldTeamProxy"
_B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
a:clearAllState()
a._is_world_team=true
a._proxy=WorldTeamBattleReportProxy:ins()
a:dataReady()
end
_B(_M,"initLayout",7641)
function initData(a)
super.initData(a)
a._max_enter_number=5
a._fight_type=2
end
_B(_M,"updateStreakLayer",2)
function showFightEndPanel(a)
local b=a._proxy:getFightEndData()
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
AudioEngine.pauseMusic()
local c=b
c.callback=function()
a:closeHandler()
WorldTeamProxy:ins().autoStartLock=false
sendNotification(g.noteConst.WORLD_TEAM_MATCH_CHECK_AUTO_BATTLE)
end
g.moduleManager.open(g.panelNameConst.worldTeamBattleEndPanel,c)
end
function getName(a)return g.sceneNameConst.worldTeamBattleReportScene end end)
_R("game/modules/worldTeam/struct/TeamInfo",function(...) module(...,seeall("lib.Class"),_PS)isleader=nil
function init(a,b)
a.all_ready_time=b["all_ready_time"]
a.avg_fight_force=b["avg_fight_force"]
a.avg_level=b["avg_level"]
a.avg_point=b["avg_point"]
a.create_time=b["create_time"]
a.is_allow=b["is_allow"]
a.start_time=b["start_time"]
a.team_id=b["team_id"]
a.members=b["members"]
a.isleader=a:isLeader()
end
function isLeader(a)
for b,c in pairs(a.members)do
if(c["isLeader"]==1)then
local d=c["extra"]["server_id"]
local e=c["extra"]["uid"]
if(g.mainData.userdata.uid==e and(g.mainData.userdata.server_id==d))then
return true
else
return false
end
end
end
end
function isAllow(a)return a.is_allow==1 end
function kickMember(a,b)
local c=nil
local d=nil
for e,f in pairs(a.members)do
if(f["index"]==b)then
d=f
c=e
break
end
end
a.members[c]=nil
return d
end
function getMyMember(a)
for b,c in pairs(a.members)do
local d=c["extra"]["server_id"]
local e=c["extra"]["uid"]
if(g.mainData.userdata.uid==e and(g.mainData.userdata.server_id==d))then
return c
end
end
end
function getMemberByIndex(a,b)
for c,d in pairs(a.members)do
if(d["index"]==b)then
return d
end
end
end
function setMemberReady(a,b,c)
local d=a:getMemberByIndex(b)
if(d)then
d["isReady"]=c
end
end
function adjust(a,b,c)
local d=nil
local e=nil
for f,g in pairs(a.members)do
if(g["index"]==b)then
d=g
elseif(g["index"]==c)then
e=g
end
end
if(d)then
d["index"]=c
end
if(e)then
e["index"]=b
end
end
function getRealPlayerNum(a)
local b=0
for c,d in pairs(a.members)do
if(d["isLeader"]==0 and(d["extra"]["isNpc"]==0 or d["extra"]["isNpc"]==2))then
b=b+1
end
end
return b
end
function getLeaderGuildPlayerNum(a)
local b=nil
local c=nil
for d,e in pairs(a.members)do
if(e["isLeader"]==1)then
b=e["extra"]["guild_id"]
c=e["extra"]["group_id"]
end
end
if(b==0)then
return 0
end
local f=0
for g,h in pairs(a.members)do
if(h["isLeader"]==0 and(h["extra"]["guild_id"]==b)and(h["extra"]["group_id"]==c))then
f=f+1
end
end
return f
end
function isShowLeaderCountDown(a)
local b=0
local c=1
local d=0
for e,f in pairs(a.members)do
b=b+1
if(f["isLeader"]==0 and(f["isReady"]==1))then
c=c+1
end
if(f["isNpc"]==1)then
d=d+1
end
end
if(b<5)then
return false
end
if(d>=4)then
return false
end
if(c<5)then
return false
end
return true
end
function isCanSendStart(a,b)
if(not a:isLeader())then
g.alertSuspend:showAlert(lang("translate_969"))
return false
end
local c=0
local d=1
for e,f in pairs(a.members)do
c=c+1
if(f["isLeader"]==0 and(f["isReady"]==1))then
d=d+1
end
end
if(c<5)then
if(b)then
g.alertSuspend:showAlert(lang("world_team_13"))
end
return false
end
if(d<5)then
if(b)then
g.alertSuspend:showAlert(lang("world_team_14"))
end
return false
end
local h={}
for i,j in pairs(a.members)do
local k=string.format("%s_%s",j["extra"]["server_id"],j["extra"]["pid"])
if(h[k]==nil)then
h[k]=true
else
g.alertSuspend:showAlert(lang("translate_1837"))
return false
end
end
return true
end
function getIndexMap(a)
local b={}
for c,d in pairs(a.members)do
b[d["index"]]=true
end
return b
end
function clearMemberReady(a)
for b,c in pairs(a.members)do
if(c["isLeader"]==0 and(c["isNpc"]==0))then
c["isReady"]=0
end
end
end
function isAllMemberNpc2(a)
local b=0
for c,d in pairs(a.members)do
if(d["isLeader"]==0 and(d["extra"]["isNpc"]==2))then
b=b+1
end
end
return b==4
end end)
_R("game/modules/worldTeam/struct/WorldTeamInfo",function(...) module(...,seeall("lib.Class"),_PS)
record_title=nil
rewardNum_free=nil
rewardNum_buyMax=nil
no_reward_num=nil
no_reward_num_total=nil
function init(a,b)
a.buy_num=b["buy_num"]
a.fight_force=b["fight_force"]
a.gift=b["gift"]
a.htid=b["htid"]
a.invite_time=b["invite_time"]
a.point=b["point"]
a.reward_info=b["reward_info"]
a.reward_num=b["reward_num"]
a.team_title=b["team_title"]
a.time_config=b["time_config"]
a.today_level=b["today_level"]
a.top_rank=b["top_rank"]
a.rank=b["rank"]
a.uname=b["uname"]
a.no_reward_num=b["no_reward_num"]
a.record_title=g.databaseManager.worldTeamTitleReader:getRowById(b["team_title"])or{title_name=""}
a:initRewardBuyNumMax()
end
function initRewardBuyNumMax(a)
a.rewardNum_buyMax=g.databaseManager.vipReader:getValueByVipAndKey(g.mainData.userdata.vip,"world_team_buy_num")
end
function getTitleName(a)return a.record_title["title_name"]end
function getCurrentRewardNum(a)return a.rewardNum_free+a.buy_num-a.reward_num end
function getCurrentNoRewardNum(a)return a.no_reward_num_total-a.no_reward_num end
function getRestBuyNum(a)return a.rewardNum_buyMax-a.buy_num end
_B(_M,"addBuyNum",1038)
function isInAttackTime(a)
local b=g.timeManager:getServerTime()
return(b>a.time_config["period_bgn_time"])and(b<a.time_config["attack_end_time"])
end
function addPoint(a,b)a.point=a.point+b end
function addRewardNum(a,b)
a.reward_num=a.reward_num+1
if a.reward_num>(a.rewardNum_free+a.buy_num)then
a.reward_num=a.rewardNum_free+a.buy_num
a:addNoRewardNum()
end
end
function addNoRewardNum(a)
a.no_reward_num=a.no_reward_num+1
if(a.no_reward_num>a.no_reward_num_total)then
a.no_reward_num=a.no_reward_num_total
end
end end)
