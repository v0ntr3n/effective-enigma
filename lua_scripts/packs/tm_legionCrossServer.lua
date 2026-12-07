local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/legionCrossServer/CrossServerFriendInfoPanel",function(...) module(...,seeall("game.game_TM.modules_TM.ranklist.components.RanklistFiendInfoPanel"),_PS)
function run(a)
super.run(a)
local b=string.format(".s%s",a.friendData.server_id%10000)
a.Label_name:setText(string.format("%s%s",a.friendData.uname,b))
a.Label_guildName:setText(a.friendData["cross_guild_name"]or lang("friend_3"))
a.panel:getUIByName("Label_gongHui1"):setText(lang("translate_4392"))
a.panel:getUIByName("Label_gongHui1"):setPositionX(589-22)
end
_BT(_M,"getName",391) end)
_R("game/game_TM/modules_TM/legionCrossServer/EnLegionCrossServerProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3)
function essentialData(a)
if g.mainData_TM.legionCrossServerData:getGuildID()then
return{
g.mainData_TM.legionCrossServerMemberData,
g.mainData_TM.legionCrossServerRenameData,
g.mainData_TM.hunshiTechData
}
end
return{}
end
_BT(_M,"enterLegion",4692,"enterLegionCopy",4271) end)
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerBasePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerHallUIAdapter=_RT"legionCrossServer.building.LegionCrossServerHallUIAdapter"
LegionCrossServerTrendsUIAdapter=_RT"legionCrossServer.building.LegionCrossServerTrendsUIAdapter"
TabButtonList=_RU"TabButtonList"
_proxy=nil
_panel=nil
_cur_build_id=nil
_cur_page=nil
_btn_list=nil
_cur_adapter=nil
page_info=LegionCrossServerConst.LEGION_CROSS_SERVER_PAGE_INFO
page_treads=LegionCrossServerConst.LEGION_CROSS_SERVER_PAGE_TRENDS
adapterMap=nil
pageMap=nil
_B(_M,"dispose",4901,"ctor",6990,"initAdapter",5730)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_info_tm")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a:initTabButtons()
a:showCurAdapter()
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initTabButtons",7881,"setTabBtnInfo",5031,"showCurAdapter",5503,"tabBtnsHandler",2462,"createEventTable",2599,"createTabSound",1920)
_BT(_M,"getName",444) end)
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerBuildItem",function(...) module(...,_SU"BaseUI",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
DZJShader=require("game.battle.fight.shaders")
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
_proxy=nil
_build_id=nil
_con_size=nil
_is_valied=nil
_red_pos=nil
_B(_M,"dispose",3652,"ctor",3530,"initLayout",8142,"setBuildId",1228)
_BT(_M,"updateLayout",8217)
_B(_M,"setRedState",5233,"setAnotherRedState",5234)
function buildHandler(a)
if LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID==a._build_id then
g.moduleManager.open(g.panelNameConst_TM.legionCrossServerBasePanel)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SHOP_ID==a._build_id then
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID==a._build_id then
if not g.mainData_TM.legionCrossServerData:getGuildID()then
return g.alertSuspend:showAlert(lang("translate_3578"))
end
if g.mainData_TM.userdata.cross_guild_war_close then
return g.alertSuspend:showAlert(lang("openfunc_1"))
end
if not SuperMapTimeUtil:isOpen()then
return g.alertSuspend:showAlert(lang("openfunc_1"))
end
g.moduleManager.open(g.panelNameConst_TM.superMapEnterPanel)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT==a._build_id then
if not g.mainData_TM.legionCrossFreightData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_4193"))
return
end
g.moduleManager.open(g.sceneNameConst_TM.legionCrossFreightScene,{["next"]="enter"},true)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID==a._build_id then
g.linkTargetManager_TM:link(g.linkTargetTypeConst_TM.TARGET_TYPE_TM_LEGION_BOSS)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID==a._build_id then
g.moduleManager.open(g.panelNameConst_TM.hunshiAltarPanel)
end
end
_B(_M,"createEventTable",533,"createTabSound",533,"checkIDIsValid",102,"createInstance",239,"playRedEffect",4861,"playAnotherRedEffect",4862,"getRedMoveAction",6309) end)
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerCreatePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
_proxy=nil
_text=nil
_B(_M,"dispose",2511)
_BT(_M,"removeNoter",861,"addNoter",1455)
_B(_M,"ctor",3050)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_found_tm")
a:setOutSideClose(true)
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_name")
b:setText(lang("legion_create"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
local c=a._panel:getUIByName("Label_24")
c:setText(lang("spend")..":")
local d=CCSize(272,50)
local e=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(d,CCScale9Sprite:create(e))
a._inputBox:setPosition(ccp(568,360))
a._inputBox:setFont("FZY4JW--GB1-0.ttf",22)
a._inputBox:setPlaceHolder(lang("legion_input_name"))
a._inputBox:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setInputMode(kEditBoxInputModeSingleLine)
a._inputBox:setReturnType(kKeyboardReturnTypeSend)
a._inputBox:setTouchPriority(-128)
a._panel:addNode(a._inputBox,2)
local f=a._panel:getUIByName("Button_found")
f:setTitleText(lang("translate_4404"))
f:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._need_gold=0
local h=g.databaseManager_TM.clanCrossServerReader:getBuildCost()
local i=nil
if h then
for j,k in pairs(h)do
if k[1]and k[2]then
i=k[1]
a._need_gold=k[2]
end
end
end
a._img_icon=a._panel:getUIByName("Image_gold")
local l=g.priceIconFactory_TM:getPriceIconPath(i)
if l then
a._img_icon:loadTexture(l)
end
local m=a._panel:getUIByName("Label_glod")
m:setText(tostring(a._need_gold))
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"closeHandler",143)
function createResponse(a)
g.moduleManager.close(g.panelNameConst_TM.legionCrossServerJoinPanel)
a:close()
local b=require("game.game_TM.modules_TM.legionCrossServer.EnLegionCrossServerProxy")
b:ins():enterLegion()
end
_B(_M,"createHandler",2740,"createEventTable",2622,"createTabSound",1942)
_BT(_M,"getName",446) end)
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerProxy",function()return function(...)
module(...,seeall("core.BaseProxy_TM"),package.seeall)LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
FormationTipUtil=require("game.game_TM.modules_TM.heroFormation.FormationTipUtil")_ins=nil _member_info=nil
_cur_upgrade_build_id=nil _new_legion_name=nil _is_opened_notice=nil itemChoose=nil
function ins(self)_ins=_ins or self:new()return _ins end
function ctor(self)super.ctor(self)self.itemChoose={}end
function _moduleRequestMethodName(self)return g.netConst_TM.CS_LEGION_CROSS_SERVER_GETGUILDINFO end
function essentialData(self)local is_close=g.mainData_TM.userdata.guildwar_close local battle_is_open=false
if not is_close then end if battle_is_open then return{g.mainData_TM.legionCrossServerAdapterData,g.mainData_TM.legionCrossServerData,
g.mainData_TM.shopClanData,g.mainData_TM.legionCrossServerCopyData,g.mainData_TM.legionCrossServerMemberData,
g.mainData_TM.legionCrossServerBattleSignData,g.mainData_TM.legionCrossServerBattleFightData,g.mainData_TM.hunshiTechData,
}else return{g.mainData_TM.legionCrossServerAdapterData,g.mainData_TM.legionCrossServerData,g.mainData_TM.legionCrossServerMemberData,
g.mainData_TM.legionCrossServerRenameData,g.mainData_TM.cleanBattleBossData,g.mainData_TM.hunshiTechData,
}end end function parseData(self,data)if"not_In_Guild"==data then g.mainData_TM.legionCrossServerData:quitLegion()
else self._member_info=nil g.mainData_TM.legionCrossServerData:setInfoData(data)sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE)
end end function getLegionChangeData(self)local is_change=g.mainData_TM.legionCrossServerData:getLegionIsChanged()
g.mainData_TM.legionCrossServerData:getLegionIsChanged(false)end
function getInfoData(self)return g.mainData_TM.legionCrossServerData:getInfoData()end
function getBuildInfoData(self,build_id)if build_id then return g.mainData_TM.legionCrossServerData:getBuildInfoData(build_id)
end end function getMaxMember(self)local info_data=g.mainData_TM.legionCrossServerData:getInfoData()if info_data then
return tonumber(info_data["member_limit"]or 0)end return 0 end
function getMemberInfo(self)if not self._member_info then self._member_info=g.mainData_TM.legionCrossServerData:getMemberInfo()
end return self._member_info end
function getCurBuildId(self)return self._cur_upgrade_build_id end
function setNewLegionName(self,name_str)self._new_legion_name=name_str end
function getNewLegionName(self)return self._new_legion_name end
function setIsOpenedNotice(self,is_open)self._is_opened_notice=is_open end
function getIsOpenNotice(self)return self._is_opened_notice end
function checkCanCreateLegion(self,legion_name)local guild_id=g.mainData_TM.legionCrossServerData:getGuildID()
if guild_id then g.alertSuspend:showAlert(lang("legion_have_legion"))return end local joincd=g.mainData_TM.legionCrossServerData:getGuildJoinCD()
local cur_time=g.timeManager:getServerTime()if cur_time<joincd then local left_time=joincd-cur_time local hour=math.ceil(left_time/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),hour))return end local name=legion_name
if not name or string.len(name)<=0 then g.alertSuspend:showAlert(lang("legion_input_name"))return end if name and g.stringUtil.utfStrLen(name)>LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
return end local my_copper=g.mainData_TM.userdata:getCopper()local need_cost=g.databaseManager_TM.clanCrossServerReader:getBuildCost()
local is_enouth=g.spendManager_TM:checkIsEnoughByFixTb(need_cost,true)if not is_enouth then return end
return true end function signIn(self,cb)local member_info=g.mainData_TM.legionCrossServerData:getMemberInfo()
if not member_info or not member_info.can_sign then g.alertSuspend:showAlert(lang("translate_3580"))
return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SIGN,
function(ret,args)if ret=="ok"then g.moduleManager.open(g.panelNameConst_TM.legionCrossServerSignPopPanel)
local gold=g.databaseManager_TM.clanCrossServerReader:getRowById(1).sign_reward g.rewardManager_TM:addRewardByFixSingleData(gold[1],false)
local info=g.mainData_TM.legionCrossServerData:getMemberInfo()if info then info.can_sign=false end g.mainData_TM.legionCrossServerData:updateSignRed()
if cb then cb()end elseif ret=="signed"then g.alertSuspend:showAlert(lang("translate_3580"))end end)end
function sendCreateLegion(self,legion_name)local need_cost=g.databaseManager_TM.clanCrossServerReader:getBuildCost()
if not g.spendManager_TM:checkIsEnoughByFixTb(need_cost,true)then return end if not self:checkCanCreateLegion(legion_name)then
return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_CREATE,
function(ret,args)self:onResponseCreateLegion(ret,args)end,{legion_name})end
function onResponseCreateLegion(self,ret,args)if not ret then g.alertSuspend:showAlert(lang("create_failed"))
return end local back=ret.ret if"ok"==back then local info=ret.info g.mainData_TM.legionCrossServerAdapterData:resetState()
g.mainData_TM.legionCrossServerData:newGuild(info)local need_cost=g.databaseManager_TM.clanCrossServerReader:getBuildCost()
g.spendManager_TM:spendByFixTb(need_cost)sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_CREATE)
g.mainData_TM.hunshiTechData:setCalculateFlag()FormationTipUtil:showFcTip()elseif"input_length_over"==back then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
elseif"used"==back then g.alertSuspend:showAlert(lang("legion_name_is_used"))elseif"blank"==back then g.alertSuspend:showAlert(lang("legion_name_has_blank"))
elseif"exceed"==back then g.alertSuspend:showAlert(lang("legion_name_has_exceed"))elseif"harmony"==back then
g.alertSuspend:showAlert(lang("legion_name_has_harmony"))elseif"joincd"==back then local joincd=g.mainData_TM.legionCrossServerData:getGuildJoinCD()
local cur_time=g.timeManager:getServerTime()local left_time=joincd-cur_time local hour=math.ceil(left_time/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),hour))end end
function updateLeader(self,data)g.mainData_TM.legionCrossServerData:updateLeader(data)end
function modifyPost(self,data)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return end local member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()local can=g.databaseManager_TM.clanCrossServerPrivilegeReader:canEditPost(member_type)
if not can then g.alertSuspend:showAlert(lang("legion_no_privilege"))return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFYPOST,
function(ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()else g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData_TM.legionCrossServerData:modifyPost(args[1])end end,{data})return true end
function modifySlogan(self,data)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return end local member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()local can=g.databaseManager_TM.clanCrossServerPrivilegeReader:canEditSlogan(member_type)
if not can then g.alertSuspend:showAlert(lang("legion_no_privilege"))return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFYSLOGAN,
function(ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()else g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData_TM.legionCrossServerData:modifySlogan(args[1])end end,{data})return true end
function memberInfo(self,sid,pid)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return end if sid and pid then g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MEMBERINFO,
function(ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()else g.mainData_TM.legionCrossServerData:onUpdateGuild(ret)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_GET_MEMBER_INFO,ret)end end,{sid,pid})end end
function checkCanBuild(self,type)if not type then return end if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))return end local member_info=self:getMemberInfo()
local contri_type=nil if member_info then contri_type=tonumber(member_info["contri_type"]or 0)end if contri_type and contri_type>0 then
g.alertSuspend:showAlert(lang("legion_has_build_tips"))return end local info_data=self:getInfoData()local cur_contri_num=info_data["contri_num"]
local member_limit=info_data["member_limit"]if cur_contri_num>=member_limit+LegionCrossServerConst.UP_BUILD_LIMIT then
g.alertSuspend:showAlert(lang("translate_915"))return end local all_cost=g.databaseManager_TM.clanCrossServerReader:getAllBuildCost()
local cost_data=all_cost[type]local cost_type=tonumber(cost_data[1]or 0)local cost=tonumber(cost_data[2]or 0)
local is_enough=g.spendManager:checkIsEnoughByInfo(cost_type,cost,true)if not is_enough then return end
return true end function build(self,type)if not self:checkCanBuild(type)then return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_CONTRIBUTE,
function(ret,args)self:buildResponse(ret,args,type)end,{type})end
function buildResponse(self,ret,args,type)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end g.mainData_TM.legionCrossServerData:onBuild(ret,args)sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_HALL_BUILD)
end function checkCanGetProgressReward(self,type)if not type then return end if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))return end local schedule_data=g.databaseManager_TM.clanCrossServerReader:getAllSchedule()
local my_progress=g.mainData_TM.legionCrossServerData:getGuildProgress()local need_progress=schedule_data[type]
local have_get=g.mainData_TM.legionCrossServerData:checkBuildBoxIsGeted(type)if have_get then g.alertSuspend:showAlert(lang("legion_get_progress_boxreward"))
return elseif my_progress>=need_progress then return true else g.alertSuspend:showAlert(lang("legion_less_progress"))
return end end function getProgressReward(self,type)if not self:checkCanGetProgressReward(type)then
return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_PROGRESS_REWARD,
function(ret,args)self:rewardResponse(ret,args)end,{type})end
function rewardResponse(self,ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end local type=args[1]g.mainData_TM.legionCrossServerData:onGetBoxReward(type)local get_reward=g.databaseManager_TM.clanCrossServerReader:getRewardBySchedule(type,g.mainData_TM.userdata.level)
g.rewardManager_TM:addRewardsByFixTb(get_reward,false)g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,get_reward)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_HALL_BOX_REWARD)end
function getBuildData(self)local all_cost=g.databaseManager_TM.clanCrossServerReader:getAllBuildCost()
local all_gain_build=g.databaseManager_TM.clanCrossServerReader:getGainAllBuild()local all_gain_contri=g.databaseManager_TM.clanCrossServerReader:getAllGainContribute()
local all_gain_schedule=g.databaseManager_TM.clanCrossServerReader:getAllGainSchedule()local back_data={}
local max_num=0 max_num=#all_cost for k,v in ipairs(all_cost)do back_data[k]={}back_data[k]["build_type"]=k
back_data[k]["build_cost"]=v back_data[k]["build_num"]=all_gain_build[k]back_data[k]["build_contribute"]=all_gain_contri[k]
back_data[k]["build_schedule"]=all_gain_schedule[k]end return back_data,max_num end
function getAllBuildIds(self)return g.databaseManager_TM.clanCrossServerBuildReader:getAllIds()end
function getBuildItemPosition(self,build_id)local db_reader=g.databaseManager_TM.clanCrossServerBuildReader:getClanBuildById(build_id)
if db_reader and db_reader["build_position"]then return ccp(db_reader["build_position"][1],db_reader["build_position"][2])
end end function checkCanRename(self,showtips)if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))return end local member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local can=g.databaseManager_TM.clanCrossServerPrivilegeReader:canRename(member_type)if not can then if showtips then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))end return end return true end
function checkCanSetPassword(self,showtips)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return end local member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()local can=g.databaseManager_TM.clanCrossServerPrivilegeReader:canChangePassword(member_type)
if not can then if showtips then g.alertSuspend:showAlert(lang("legion_appoint_tips"))end return end
return true end function checkCanChangeIcon(self,showtips)if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))return end local member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local can=g.databaseManager_TM.clanCrossServerPrivilegeReader:canChangeIcon(member_type)if not can then
if showtips then g.alertSuspend:showAlert(lang("legion_appoint_tips"))end return end return true end
function checkCanSetQQ(self,showtips)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return end local member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()local can=g.databaseManager_TM.clanCrossServerPrivilegeReader:canSetQQ(member_type)
if not can then if showtips then g.alertSuspend:showAlert(lang("legion_appoint_tips"))end return end
return true end function checkCanOpenSetPanel(self)if self:checkCanRename()then return true end if self:checkCanChangeIcon()then
return true end if self:checkCanSetPassword()then return true end if self:checkCanSetQQ()then return end
g.alertSuspend:showAlert(lang("legion_setting_tip"))end
function checkCanSendRename(self,legion_name)if not self:checkCanRename(true)then return end local name=legion_name
if not name or string.len(name)<=0 then g.alertSuspend:showAlert(lang("legion_input_name"))return end if name and g.stringUtil.utfStrLen(name)>LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
return end local gold=self:getGoldNum()if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,gold,true)then
return end return true end function getGoldNum(self)local cost=g.databaseManager_TM.clanCrossServerReader:getRenameCost()
local goldNum=g.util.getCostByTimes(cost,g.mainData_TM.legionCrossServerData.clan_uname_change_num or 1)
return goldNum end function sendRename(self,password,cost_num)local new_name=self._new_legion_name if not self:checkCanSendRename(new_name)then
return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFY_NAME,
function(ret,args)self:onResponseRename(ret,args,cost_num)end,{new_name,password})end
function onResponseRename(self,ret,args,cost_num)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end local legion_name=args[1]local back=ret local password_close=true local rename_close=false if"ok"==back then
g.mainData_TM.legionCrossServerData:setGuildName(legion_name)g.mainData_TM.userdata:delCopper(cost_num)g.mainData_TM.legionCrossServerData.clan_uname_change_num=g.mainData_TM.legionCrossServerData.clan_uname_change_num+1
g.alertSuspend:showAlert(lang("legion_rename_sucess_tip"))self._new_legion_name=nil rename_close=true
elseif"input_length_over"==back then g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
elseif"used"==back then g.alertSuspend:showAlert(lang("legion_name_is_used"))elseif"blank"==back then g.alertSuspend:showAlert(lang("legion_name_has_blank"))
elseif"exceed"==back then g.alertSuspend:showAlert(lang("legion_name_has_exceed"))elseif"harmony"==back then
g.alertSuspend:showAlert(lang("legion_name_has_harmony"))elseif"passWdError"==back then password_close=false
g.alertSuspend:showAlert(string.format("%s%s",lang("legion_password"),lang("legion_password_error")))end
if rename_close then g.moduleManager.close(g.panelNameConst_TM.legionCrossServerRenamePanel)end if password_close then
g.moduleManager.close(g.panelNameConst_TM.legionCrossServerPasswordPanel)end end
function checkPassword(self,password,show_tip)local name=password if not name or string.len(name)<=0 then
if show_tip then g.alertSuspend:showAlert(lang("legion_passwrod_input_empty"))end return end if string.len(name)~=LegionCrossServerConst.LEGION_CROSS_SERVER_PASSWORD_LENGTH then
if show_tip then g.alertSuspend:showAlert(lang("legion_password_length_tip"))end return end if name=="000000"or(tonumber(name)and tonumber(name)>0)then
return true else if show_tip then g.alertSuspend:showAlert(lang("legion_password_length_tip"))end return
end end function sendResetPassword(self,old,new,new_again,call_back)if old and new and new_again then if not self:checkPassword(old)then
g.alertSuspend:showAlert(string.format("%s%s",lang("legion_old_password"),lang("legion_password_error")))
return end if not self:checkPassword(new,true)or not self:checkPassword(new_again,true)then return end if new~=new_again then
g.alertSuspend:showAlert(lang("legion_again_error"))return end if old==new then g.alertSuspend:showAlert(lang("legion_password_the_same_tip"))
return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFY_PASSWORD,
function(ret,args)self:onResponseResetPassword(ret,call_back)end,{old,new})end end
function onResponseResetPassword(self,ret,call_back)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end local back=ret if"ok"==back then if call_back then call_back()end g.alertSuspend:showAlert(lang("legion_sucess_set_password"))
elseif"passWdError"==ret then g.alertSuspend:showAlert(string.format("%s%s",lang("legion_old_password"),lang("legion_password_error")))
end end function checkQQ(self,qq,show_tip)if not qq or string.len(qq)<=0 then if show_tip then g.alertSuspend:showAlert(lang("legion_set_qq_empty"))
end return end if string.len(qq)>LegionCrossServerConst.LEGION_CROSS_SERVER_QQ_LENGTH then if show_tip then
g.alertSuspend:showAlert(lang("legion_qq_pass_length"))end return end if tonumber(qq)and tonumber(qq)>0 then
return true else g.alertSuspend:showAlert(lang("legion_input_number"))return end end
function sendSetQQ(self,qq,call_back)if not self:checkQQ(qq,true)then return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_QQ,
function(ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()elseif"ok"==ret then
g.mainData_TM.legionCrossServerData:modifyQQ(qq)if call_back then call_back()end elseif"input_error"==ret then
g.alertSuspend:showAlert(lang("legion_qq_input_error"))end end,{qq})end
function sendChangeGuildIcon(self,icon_id)if not self:checkCanChangeIcon(true)then return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_ICON,
function(ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()elseif"ok"==ret then
g.mainData_TM.legionCrossServerData:modifyGuildIcon(icon_id)end end,{icon_id})end
end end,true)
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerRedManager",function(...) module(...,seeall("game.game_TM.modules_TM.legionBattle.BaseLegionRedManager"),_PS)
_ins=nil
_ignoreNilKey=true
function ins(a)
if not rawget(_M,"_ins")then rawset(_M,"_ins",a:new())end
return rawget(_M,"_ins")
end
function _getNotes(a)
return{
g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,
g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,
g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,
g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_RED,
g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_TOWER_RED,
}
end
function _getMenuTarget(a)
return g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_LEGION_CROSS_SERVER
end end)
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerScene",function()return function(...)
module(...,seeall("ui.BaseScene"),package.seeall)LegionCrossServerProxy=require("game.game_TM.modules_TM.legionCrossServer.LegionCrossServerProxy")
UIEffectUtil=require("ui.UIEffectUtil")LegionCrossServerBuildItem=require("game.game_TM.modules_TM.legionCrossServer.LegionCrossServerBuildItem")
ChatConst=require("game.consts.ChatConst")LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
Image=require("ui.Image")_proxy=nil _battle_proxy=nil _show_build_id=nil _build_items=nil _timer=nil
function dispose(self)g.assetManager:removeSpriteFrameByName("UI_clan_cross_server")g.assetManager:removeSpriteFrameByName("clanBuilding")
self._proxy=nil self._show_build_id=nil self._build_items=nil self:removeRes()self:removeNoter()self:removeBindable()
self:removeTimer()super.dispose(self)end
function removeNoter(self)removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE,self)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,self)removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,self)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_RED,self)removeNotification(g.noteConst_TM.CHAT_MSG_CHANGE,self)
removeNotification(g.superMapConst_TM.CC_NOTE_MAP_TASK_RP,self)end
function addNoter(self)regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE,self.updateAllInfo,self)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,self.onUpdateBuildRp,self)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,self.updateMemberRed,self)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_RED,self.updateRenameRed,self)
regNotification(g.noteConst_TM.CHAT_MSG_CHANGE,self.updateChatRed,self)regNotification(g.superMapConst_TM.CC_NOTE_MAP_TASK_RP,self.updateLegionBattleTip,self)
end function addBindable(self)g.mainData_TM.legionCrossServerData:bindSetter("_guild_level_change",self.updateGuildLevel,self)
g.mainData_TM.legionCrossServerData:bindSetter("_guild_post_change",self.updateGuildPost,self)g.mainData_TM.legionCrossServerData:bindSetter("_guild_qq_change",self.updateGuildQQ,self)
g.mainData_TM.legionCrossServerData:bindSetter("_guild_name",self.updateGuildName,self)g.mainData_TM.legionCrossServerData:bindSetter("_guild_build_change",self.updateGuildLevel,self)
g.mainData_TM.legionCrossServerData:bindSetter("_guild_icon_change",self.updateGuildIcon,self)g.mainData_TM.legionCrossServerData:bindSetter("_guild_sign_change",self.onRecvSign,self)
end function removeBindable(self)g.mainData_TM.legionCrossServerData:unbindSetter("_guild_level_change",self)
g.mainData_TM.legionCrossServerData:unbindSetter("_guild_post_change",self)g.mainData_TM.legionCrossServerData:unbindSetter("_guild_name",self)
g.mainData_TM.legionCrossServerData:unbindSetter("_guild_qq_change",self)g.mainData_TM.legionCrossServerData:unbindSetter("_guild_build_change",self)
g.mainData_TM.legionCrossServerData:unbindSetter("_guild_icon_change",self)g.mainData_TM.legionCrossServerData:unbindSetter("_guild_sign_change",self)
end function loadRes(self)g.assetManager:loadRes("common/UI_effcet_tongmingyouli")end
function removeRes(self)g.assetManager:removeRes("common/UI_effcet_tongmingyouli")end
function ctor(self,options)super.ctor(self,options)g.assetManager:addSpriteFrameByName("UI_clan")g.assetManager:addSpriteFrameByName("clanBuilding")
self:loadRes()self._proxy=LegionCrossServerProxy:ins()self._proxy:getLegionChangeData()self._proxy:checkDataAvialable(function()self:dataReady()end)
end function dataReady(self)self:initLayout()self:initBuildItems()self:addNoter()self:addBindable()self:sceneReady()
self:updateSignRed()self:updateRenameRed()self:updateMemberRed()self:updateBuildRp()end
function sceneReady(self)super.sceneReady(self)local is_open=self._proxy:getIsOpenNotice()if not is_open then
local info_data=self._proxy:getInfoData()local post=info_data["post"]if post and string.len(post)>0 then
g.moduleManager.open(g.panelNameConst_TM.legionCrossServerAnnouncementPanel)self._proxy:setIsOpenedNotice(true)
end end end function initLayout(self)self._panel=g.baseJsonUI:new("UI_clan_cross_server_main_tm")self._panel:addEvent(self:createEventTable())
self._panel:addTouchBeginSoundMap(self:createTabSound())self:addWidget(self._panel)self._img_bg=self._panel:getUIByName("Image_bg")
g.selfAdaptationBgUtil.setLayoutScaleX(self._img_bg)self._lb_legion_name=self._panel:getUIByName("Label_clanName")
local lb_level_name=self._panel:getUIByName("Label_lv")lb_level_name:setText("LV.")self._lb_level=self._panel:getUIByName("Label_level")
self._progress_level=self._panel:getUIByName("ProgressBar_buildValue")self._lb_progress_level=self._panel:getUIByName("Label_buildValue")
local lb_qq_name=self._panel:getUIByName("Label_qq")lb_qq_name:setText(string.format("%s:",lang("legion_qq_qun")))
self._lb_qq=self._panel:getUIByName("Label_qq_number")self._lb_qq:setText(" ")self._layer_top=self._panel:getUIByName("Panel_top")
self._layer_top:setZOrder(20)self._layer_bottom=self._panel:getUIByName("Panel_bottom")self._img_post_dialog=self._panel:getUIByName("Image_notice")
self._lb_notice=self._panel:getUIByName("Label_notice")self._img_post_dialog:setVisible(false)self._img_post_dialog:setZOrder(30)
self._lb_notice:setZOrder(31)self._layer_bottom:setZOrder(32)self._img_member_red=self._panel:getUIByName("Image_red")
self._img_member_red:setVisible(false)self._btn_sign=self._panel:getUIByName("Button_sign_in")self._label_sign=self._panel:getUIByName("Label_sign_in")
self._img_sign_red=self._panel:getUIByName("Image_SignInRed")self._img_sign_red:setVisible(false)self.Image_red_clanRename=self._panel:getUIByName("Image_red_clanRename")
self.Image_red_clanRename:setVisible(false)self.Panel_clanRename_effect=self._panel:getUIByName("Panel_clanRename_effect")
self.effect_clanRename=self.effect_clanRename or UIEffectUtil:playArmature("UI_effcet_tongmingyouli",nil,ccp(0,0),1,self.Panel_clanRename_effect,0,nil,nil,1)
self.effect_clanRename:setScale(0.8)if g.mainData_TM.legionCrossServerRenameData:isGainAll()then self.effect_clanRename:setVisible(false)
else self.effect_clanRename:setVisible(true)end self._img_chat_red=self._panel:getUIByName("Image_red_chat")
self._img_chat_red:setVisible(false)self._img_legion_icon=self._panel:getUIByName("Image_clan_icon")g.util.addLabelStroke(self._lb_legion_name)
g.util.addLabelStroke(lb_level_name)g.util.addLabelStroke(self._lb_level)g.util.addLabelStroke(lb_qq_name)
g.util.addLabelStroke(self._lb_qq)g.util.addLabelStroke(self._lb_progress_level)g.util.addLabelStroke(self._label_sign,ccc3(255,248,208))
self:updateLegionInfo()self:initTimer()end
function updateLegionInfo(self)self:updateGuildName()self:updateGuildLevel()self:updateGuildPost()self:updateGuildQQ()
self:updateGuildIcon()end function updateGuildName(self)local legion_name=g.mainData_TM.legionCrossServerData:getGuildName()
self._lb_legion_name:setText(legion_name)end
function onRecvSign(self)self._proxy:checkDataAvialable(function()self:updateGuildLevel()end)end
function updateGuildLevel(self)local level=g.mainData_TM.legionCrossServerData:getGuildLevel()self._lb_level:setText(tostring(level))
local max_level=g.databaseManager_TM.clanCrossServerBuildReader:getMaxLevel(LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID)
local percent=0 local percent_txt=""if level>=max_level then percent=100 percent_txt="LV.MAX"else local info_data=self._proxy:getInfoData()
local build=info_data["curr_exp"]or""local need_build_num=g.databaseManager_TM.clanCrossServerBuildReader:getUpScore(LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID,level)or 0
percent=build*100/need_build_num percent_txt=string.format("%d/%d",build,need_build_num)end self._progress_level:setPercent(percent)
self._lb_progress_level:setText(percent_txt)self:updateLegionBattleTip()end
function updateGuildPost(self)local info_data=self._proxy:getInfoData()local post=info_data["post"]if self._lb_notice then
self._lb_notice:setText(post)end end
function updateGuildQQ(self)local info_data=self._proxy:getInfoData()local qq=info_data["qq"]if self._lb_qq then
if qq then self._lb_qq:setText(qq)else self._lb_qq:setText(lang("legion_not_set"))end end end
function updateGuildIcon(self)local icon_id=g.mainData_TM.legionCrossServerData:getGuildIconId()if icon_id then
local path=g.databaseManager.clanIconReader:getIconPathById(icon_id)if path then self._img_legion_icon:setScale(0.8)
self._img_legion_icon:loadTexture(path)end end end
function initBuildItems(self)self._build_items={}local zorder=1 local all_build_ids=self._proxy:getAllBuildIds()
if all_build_ids then for k,id in pairs(all_build_ids)do local item=LegionCrossServerBuildItem:new()item:setBuildId(id)
local pos=self._proxy:getBuildItemPosition(id)local height=CCEGLView:sharedOpenGLView():getDesignResolutionSize().height
if g.layerManager.selfAdaptation_scaleX>1.05 then pos.x=(pos.x-370)*g.layerManager.selfAdaptation_scaleX+370
end item:setPosition(pos)local topZorder=20 if id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID then
zorder=topZorder elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT then zorder=topZorder
elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID then zorder=topZorder-1 elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID then
zorder=topZorder-1 elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID then zorder=topZorder-2
end self._panel:addChild(item,zorder)self._build_items[id]=item end end end
function removeTimer(self)if self._timer then g.timerManager:removeTimer(self._timer)self._timer=nil end
end function initTimer(self)self:removeTimer()self._timer=g.timerManager:addTimer(6,function()self:onTimer()end)
end function onTimer(self)if self._img_post_dialog then local info_data=self._proxy:getInfoData()local post=info_data["post"]
if post and string.len(post)>0 then self._img_post_dialog:setVisible(true)else self._img_post_dialog:setVisible(false)
end local cbFn=function()self._img_post_dialog:setVisible(false)end g.util:performWithDelay(self,cbFn,3)
end end function updateAllInfo(self)self:updateLegionInfo()end
function updateShopRed(self)end
function updateBuildRp(self)if not self._build_items then return end for id,v in pairs(self._build_items)do
local item=v if item then if id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID then local isShow=g.mainData_TM.legionCrossServerData:checkBossRp()
item:setRedState(isShow)elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SIGN_ID then self:updateSignRed()
elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID then self:updateLegionBattleTip()elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID then
self:updateJitanRed()end end end end
function onUpdateBuildRp(self,noter)if not self._build_items then return end local id=noter.data.key
local item=self._build_items[id]if item then if id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID then
local isShow=g.mainData_TM.legionCrossServerData:checkBossRp()item:setRedState(isShow)elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SIGN_ID then
self:updateSignRed()elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID then self:updateLegionBattleTip()
elseif id==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID then self:updateJitanRed()end end
end function updateJitanRed(self)if not self._build_items then return end local isShowRed=false local id=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID
local item=self._build_items[id]local techRed=g.mainData_TM.hunshiTechData:getTechRedPoint()item:setRedState(techRed)
end function updateRenameRed(self)local isShow=g.mainData_TM.legionCrossServerRenameData:getFuncRedPoint()
self.Image_red_clanRename:setVisible(isShow)end
function updateSignRed(self)local member_info=g.mainData_TM.legionCrossServerData:getMemberInfo()if not member_info then
self._img_sign_red:setVisible(false)return end local can_sign=member_info.can_sign and true or false self._img_sign_red:setVisible(can_sign)
end function updateLegionCopyRed(self)if not self._build_items then return end local id=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID
local item=self._build_items[id]if item then local state=g.mainData_TM.superMapCopyData:getCanReceive()and g.mainData_TM.superMapCopyData:isOpen()
item:setAnotherRedState(state)if state then item:setRedState(false)else local attack_state=g.mainData_TM.superMapCopyData:getCanChallenge()and g.mainData_TM.superMapCopyData:isOpen()
item:setRedState(attack_state)end end end
function updateAwakeCopyRed(self)if not self._build_items then return end local id=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_TOWER_ID
local item=self._build_items[id]if item then local state=g.mainData_TM.awakeCopyData:checkOnlyHaveAttackTimes()
item:setRedState(state)end end
function updateMemberRed(self)local state=g.mainData_TM.legionCrossServerMemberData:checkHasApply()self._img_member_red:setVisible(state)
end function updateLegionBattleTip(self)local is_close=g.mainData_TM.userdata.guildwar_close local battle_is_open=false
if not is_close then local fun_is_open=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_1006)
if fun_is_open then battle_is_open=true end end if not self._build_items then return end local id=LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID
local item=self._build_items[id]if item then local state=battle_is_open and g.mainData_TM.superMapTaskData:getSuperMapTaskRpState()
item:setAnotherRedState(state)item:setRedState(false)end end
function updateChatRed(self,noter)local channel=noter.data.redChannel if channel==ChatConst.CHAT_TAB_GUILD then
self._img_chat_red:setVisible(true)end end
function updateGrainRed(self)if not self._build_items then return end local id=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_CANBAOGE_ID
local item=self._build_items[id]if item then local state=g.mainData_TM.robGrainData:checkQuickEntry()item:setRedState(state)
end end function updateFreightRed(self)if not self._build_items then return end local id=LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT
local item=self._build_items[id]if item then local state=g.mainData_TM.legionCrossFreightData:checkQuickEntry()
item:setRedState(state)end end
function memberHandler(self)g.moduleManager.open(g.panelNameConst_TM.legionCrossServerMemberPanel)end
function signHandler(self)self._proxy:signIn(function()self:updateSignRed()end)end
function onClickRename(self)if not g.mainData_TM.legionCrossServerRenameData:isActOpen()then g.alertSuspend:showAlert(lang("translate_4479"))
return end g.moduleManager.open(g.panelNameConst_TM.legionCrossServerRenameActPanel)end
function chatHandler(self)g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_TIMEMACHINE})
self._img_chat_red:setVisible(false)end
function otherLegionHandler(self)g.moduleManager.open(g.panelNameConst_TM.legionCrossServerJoinPanel)end
function closeHandler(self)g.moduleManager.backScene()end
function battleHandler(self)g.moduleManager.open(g.sceneNameConst_TM.legionCrossServerBattleMapScene,nil,true)
end function backScene(self)super.backScene(self)if g.mainData_TM.legionCrossServerData:getGuildID()then
end self:updateLegionBattleTip()end
function createEventTable(self)local t={}t["Button_member"]=function()self:memberHandler()end t["Button_chat"]=function()self:chatHandler()end
t["Button_other"]=function()self:otherLegionHandler()end t["Button_back"]=function()self:closeHandler()end
t["Button_sign_in"]=function()self:signHandler()end t["Button_clanRename"]=function()self:onClickRename()end
return t end function createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
tab["Button_member"]=g.soundConst.SOUND_MEMBER tab["Button_chat"]=g.soundConst.SOUND_CHAT tab["Button_other"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_sign_in"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_clanRename"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end
end end,true)
_R("game/game_TM/modules_TM/legionCrossServer/building/LegionCrossServerAnnouncementPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
_proxy=nil
_B(_M,"dispose",1651)
_BT(_M,"removeBindable",1093)
_B(_M,"ctor",3813)
_BT(_M,"addBindable",1714)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_announcement_tm")
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_title")
b:setText(lang("notice"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Label_2"):setText(string.format("%s:",lang("legion_leader")))
a._lb_post=a._panel:getUIByName("Label_content")
a._lb_guild_leader=a._panel:getUIByName("Label_name")
a:updateGuildPost()
a:updateGuildLeader()
end
_B(_M,"updateGuildPost",3832,"updateGuildLeader",3830)
_BT(_M,"getName",442) end)
_R("game/game_TM/modules_TM/legionCrossServer/building/LegionCrossServerHallUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
ChatConst=_RC"ChatConst"
EditBox=_RU"EditBox"
_proxy=nil
_panel=nil
_post_type="post"
_slogan_type="slogan"
_cur_type=nil
_B(_M,"dispose",4903)
_BT(_M,"removeNoter",2370,"addNoter",3446,"addBindable",5925,"removeBindable",5149)
_B(_M,"ctor",2395,"dataReady",1556)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_infoItem1_tm")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Image_post")
local c=ccp(b:getPosition())
local d=b:getSize()
local e="FZY4JW--GB1-0.ttf"
local f=CCSize(d.width-80,130)
local h=ccp(c.x+d.width*0.5-20,c.y+d.height*0.5)
local i=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a._input_post=EditBox:new(f,i,true)
a._input_post:setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))
a._input_post:setFont(e,20)
a._input_post:setMaxLength(LegionCrossServerConst.LEGION_CROSS_SERVER_POST_LENGTH)
a._input_post:setAnchorPoint(CCPoint(0.5,0.5))
a._input_post:setPosition(h)
a._input_post:setPlaceHolder(lang("legion_input_infor"))
a._panel:addNode(a._input_post,3)
a._input_post:setReturnType(kKeyboardReturnTypeSend)
local j=a._panel:getUIByName("Image_slogan")
local k=ccp(j:getPosition())
local l=j:getSize()
local m=ccp(k.x+l.width*0.5-20,k.y+l.height*0.5)
a._input_slogan=EditBox:new(f,i,true)
a._input_slogan:setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))
a._input_slogan:setFont(e,20)
a._input_slogan:setMaxLength(LegionCrossServerConst.LEGION_CROSS_SERVER_SLOGAN_LENGTH)
a._input_slogan:setAnchorPoint(CCPoint(0.5,0.5))
a._input_slogan:setPosition(m)
a._input_slogan:setPlaceHolder(lang("legion_input_declara"))
a._panel:addNode(a._input_slogan,1)
a._input_slogan:setReturnType(kKeyboardReturnTypeSend)
a._btn_edit_post=a._panel:getUIByName("Button_edit_post")
a._btn_edit_post:setVisible(false)
a._btn_edit_post:setTouchEnabled(false)
a._btn_edit_slogan=a._panel:getUIByName("Button_edit_slogan")
a._btn_edit_slogan:setVisible(false)
a._btn_edit_slogan:setTouchEnabled(false)
a._btn_sure_post=a._panel:getUIByName("Button_sure_post")
a._btn_sure_slogan=a._panel:getUIByName("Button_sure_slogan")
a._btn_sure_post:setVisible(false)
a._btn_sure_slogan:setVisible(false)
a._btn_set=a._panel:getUIByName("Button_set")
a._btn_set:enableTitleStroke(ccc3(0x5b,0x2e,0x09),1,true)
a._btn_set:setTitleOffsetPosition(ccp(15,0))
a._panel:getUIByName("Label_clanmember"):setText(string.format("%s:",lang("leion_member")))
a._panel:getUIByName("Label_clanleader"):setText(string.format("%s:",lang("legion_leader")))
a._panel:getUIByName("Label_clanbulid"):setText(string.format("%s:",lang("legion_build")))
a._panel:getUIByName("Label_qq"):setText(string.format("%s:",lang("legion_qq")))
a._lb_guild_name=a._panel:getUIByName("Label_guild_name")
g.util.addLabelStroke(a._lb_guild_name,ccc3(0x5b,0x2e,0x09))
a._lb_guild_leader=a._panel:getUIByName("Label_guild_leader")
a._lb_member=a._panel:getUIByName("Label_guild_member")
a._lb_limit=a._panel:getUIByName("Label_guild_limit")
a._lb_build=a._panel:getUIByName("Label_guild_bulid")
a._lb_qq=a._panel:getUIByName("Label_QQ_number")
a._lb_qq:setText(" ")
a._img_icon=a._panel:getUIByName("Image_icon")
a._lb_level=a._panel:getUIByName("Label_level")
g.util.addLabelStroke(a._lb_guild_name,ccc3(0x5b,0x2e,0x09))
a:updateView()
local n=function(b,c)
if c=="began"then
a._btn_sure_post:setVisible(true)
end
end
a._input_post:registerScriptEditBoxHandler(n)
local o=function(b,c)
if c=="began"then
a._btn_sure_slogan:setVisible(true)
end
end
a._input_slogan:registerScriptEditBoxHandler(o)
end
_BT(_M,"updateView",7700,"updateGuildName",2744)
_B(_M,"updateGuildQQ",3995)
function updateGuildIcon(a)
local b=g.mainData_TM.legionCrossServerData:getGuildIconId()
if b then
local c=g.databaseManager.clanIconReader:getIconPathById(b)
if c then
a._img_icon:loadTexture(c)
end
end
end
_BT(_M,"updateBuildNum",6442)
_B(_M,"updateLeader",6029,"updateInputBox",3875)
_BT(_M,"announceHandler",7533,"declarationHandler",7544,"settingHandler",5448)
_B(_M,"createEventTable",5220,"createTabSound",4391) end)
_R("game/game_TM/modules_TM/legionCrossServer/building/LegionCrossServerSignPopPanel",function(...) module(...,_SU"BasePanel",_PS)UIEffectUtil=require"ui.UIEffectUtil"_info=nil
function dispose(a)a._info=nil a:removeRes()super.dispose(a)end
_B(_M,"removeRes",1086,"loadRes",1083,"createEventTab",533)
function ctor(a,b,c)super.ctor(a)a:loadRes()a._info=c a:initLayout()a:initHideLabel()a:updateValue()a:playPanelEffect()a:setOutSideClose(true,true)end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_clan_cross_server_build_pop_tm"a._panel:addEvent(a:createEventTab())a:addWidget(a._panel)a:setBlackBg()a._lb_att1_name=a._panel:getUIByName"Label_add_name_1"a._lb_att2_name=a._panel:getUIByName"Label_add_name_2"a._lb_att3_name=a._panel:getUIByName"Label_add_name_3"a._lb_att4_name=a._panel:getUIByName"Label_add_name_4"a._lb_att5_name=a._panel:getUIByName"Label_add_name_5"a._lb_att6_name=a._panel:getUIByName"Label_add_name_6"a._lb_att1=a._panel:getUIByName"Label_add_1"a._lb_att2=a._panel:getUIByName"Label_add_2"a._lb_att3=a._panel:getUIByName"Label_add_3"a._lb_att4=a._panel:getUIByName"Label_add_4"a._lb_att5=a._panel:getUIByName"Label_add_5"a._lb_att6=a._panel:getUIByName"Label_add_6"end
_B(_M,"initHideLabel",2)
function updateValue(a)local b=g.databaseManager_TM.clanCrossServerReader:getRowById(1).sign_reward local c=g.databaseManager_TM.clanCrossServerReader:getRowById(1).sign_exp a._lb_att1:setText(string.format(lang"translate_3593",c))for d,e in ipairs(b)do local f=g.priceIconFactory_TM:getPriceNameByTypeAndID(e[1],e[2])local h=e[3]a["_lb_att"..(d+1).."_name"]:setText(f)a["_lb_att"..(d+1)]:setText("+"..h)a["_lb_att"..(d+1).."_name"]:setVisible(true)end for i=#b+2,6 do a["_lb_att"..i]:setVisible(false)a["_lb_att"..(i).."_name"]:setVisible(false)end end
function playPanelEffect(a)local b=a._panel:getUIByName"Image_bg"local c=ccp(b:getPosition())c.y=c.y+b:getSize().height*.5 UIEffectUtil:playArmature("zhandoushengliTX_hengfu_guang",nil,c,-1,a._panel)AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BUILD_SUCCESS)end
function playLabelEffect(a)if a._lb_att1_name then a._lb_att1_name:setVisible(true)end if a._lb_att1 then a._lb_att1:setVisible(true)end if a._lb_att3_name then a._lb_att3_name:setVisible(true)end if a._lb_att3 then a._lb_att3:setVisible(true)end a:setOutSideClose(true,true)end
_B(_M,"playSignalLabelAction",7811)
_BT(_M,"getName",455) end)
_R("game/game_TM/modules_TM/legionCrossServer/building/LegionCrossServerTreadsCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_label=nil
_index=nil
_size=nil
_data=nil
_B(_M,"dispose",3152)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_infoItem3_tm")
a:addChild(a._panel)
a._size=a._panel:getSize()
a:setSize(a._size)
a:setTouchEnabled(false)
a._img_bg=a._panel:getUIByName("Image_bg")
end
_B(_M,"setData",3636)
_BT(_M,"updateCell",8418)
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/game_TM/modules_TM/legionCrossServer/building/LegionCrossServerTrendsUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
LegionCrossServerTrendsProxy=_RT"legionCrossServer.building.LegionCrossServerTrendsProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerTreadsCell=_RT"legionCrossServer.building.LegionCrossServerTreadsCell"
_proxy=nil
_B(_M,"dispose",3915,"ctor",4253)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_infoItem2_tm")
a._listview=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,LegionCrossServerTreadsCell,50,5,1,865)
end
_B(_M,"dataReady",2137) end)
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerApplyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerMemberProxy=_RT"legionCrossServer.info.LegionCrossServerMemberProxy"
_panel=nil
_proxy=nil
_B(_M,"dispose",3150,"clearData",3977)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossServerMemberProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_cross_server_memberapply_tm")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
local b=a._panel:getUIByName("Label_ability_0")
b:setText(lang("fight_force")..":")
a._lb_level=a._panel:getUIByName("Label_level")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_ability=a._panel:getUIByName("Label_ability")
a._img_icon_bg=a._panel:getUIByName("Image_icon_bg")
local c=a._panel:getUIByName("Button_accept")
c:setTitleText(lang("legion_accept"))
c:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local d=a._panel:getUIByName("Button_refuse")
d:setTitleText(lang("legion_refuse"))
d:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",3762,"updateCell",6929)
_BT(_M,"setUserHead",7922)
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",4981,"setSelected",2,"cancelSelected",2)
function acceptHandler(a)a._proxy:doAgreeApply(a._data)end
function refuseHandler(a)a._proxy:dorefuseApply(a._data)end
_B(_M,"createEventTable",4182,"createTabSound",3335) end)
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerAppointPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerMemberProxy=_RT"legionCrossServer.info.LegionCrossServerMemberProxy"
LegionCrossServerPositionCell=_RT"legionCrossServer.info.LegionCrossServerPositionCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_proxy=nil
_B(_M,"dispose",1652,"removeNoter",639,"addNoter",1199,"ctor",5251)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_appoint_tm")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_appoint")
b:setText(lang("legion_appoint"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a._listview=a._panel:getUIByName("ListView_appointlist")
a._listview:setTouchEnabled(true)
local c={}
table.insert(c,LegionCrossServerConst.LEADER)
table.insert(c,LegionCrossServerConst.VICE_LEADER)
table.insert(c,LegionCrossServerConst.ELDERS)
table.insert(c,LegionCrossServerConst.ORDINARY_MEMBER)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,LegionCrossServerPositionCell,50,30,1,240,0)
a._list_adapter:resetData(c)
end
_B(_M,"appoint",4215,"getAppointNote",1515,"createEventTable",533,"closeHandler",143)
_BT(_M,"getName",443) end)
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerCheckMemberPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerMemberProxy=_RT"legionCrossServer.info.LegionCrossServerMemberProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
HeadIcon=_RU"headIcon.headIcon"
_proxy=nil
_data=nil
_B(_M,"dispose",976,"clearData",170,"ctor",4970)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_membeinfo_tm")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_memberinfoname")
b:setText(lang("legion_member_info"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
local c=a._panel:getUIByName("Label_level_name")
c:setText(lang("level")..":")
local d=a._panel:getUIByName("Label_zhanli_0")
d:setText(lang("fight_force")..":")
local e=a._data["uname"]or" "
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_name:setText(e)
a._img_icon_bg=a._panel:getUIByName("Image_head")
local f=a._data["fight_force"]or 0
a._lb_ablity=a._panel:getUIByName("Label_ability")
a._lb_ablity:setText(tostring(f))
a._lb_server=a._panel:getUIByName("Label_server_name")
a._lb_server:setText(tostring(g.util:getServerNameById(a._data.server_id)))
a.Image_vipBg=a._panel:getUIByName("Image_vipBg")
a.Image_vipBg:setVisible(false)
local h=a._data["level"]or 0
a._lb_level=a._panel:getUIByName("Label_level")
a._lb_level:setText(tostring(h))
a._btn_friend=a._panel:getUIByName("Button_friend")
a._btn_friend:setVisible(false)
a._btn_chat=a._panel:getUIByName("Button_talk")
a._btn_chat:setVisible(false)
a._btn_appoint=a._panel:getUIByName("Button_appoint")
a._btn_check=a._panel:getUIByName("Button_check")
a._btn_fight=a._panel:getUIByName("Button_pk")
a._btn_friend:setTitleText(lang("legion_add_friend"))
a._btn_chat:setTitleText(lang("legion_private_chat"))
a._btn_appoint:setTitleText(lang("legion_appoint"))
a._btn_check:setTitleText(lang("legion_check_formation"))
a._btn_fight:setTitleText(lang("legion_fight"))
a._btn_friend:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_chat:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_appoint:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_check:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_fight:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setUserHead()
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setUserHead",7380,"removeUserHead",2231,"updateViewByInfo",36,"friendHandler",1798)
_BT(_M,"chatHandler",4435)
_B(_M,"appointHandler",788,"checkFormationHandler",790,"fightHandler",791,"flowersHandler",2,"createEventTable",6424,"createTabSound",5612)
_BT(_M,"getName",445) end)
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerMemberCell",function()return function(...)
module(...,seeall("ui.BaseListViewCell"),package.seeall)LegionCrossServerMemberProxy=require("game.game_TM.modules_TM.legionCrossServer.info.LegionCrossServerMemberProxy")
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")_panel=nil _proxy=nil
function dispose(self)self._panel=nil self._data=nil self._proxy=nil self:clearData()self:removeNoter()
super.dispose(self)end function clearData(self)self:removeUserHead()if self._note_head_icon and hasNotification(self._note_head_icon,self)then
removeNotification(self._note_head_icon,self)end self._note_head_icon=nil end
function removeNoter(self)removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_LEADER_UPDATE,self)
end function ctor(self)super.ctor(self)self._proxy=LegionCrossServerMemberProxy:ins()self._panel=g.baseJsonUI:new("UI_clan_cross_server_member_tm")
self._panel:addEvent(self:createEventTable())self:setSize(self._panel:getSize())self:addChild(self._panel)
local lb_force_name=self._panel:getUIByName("Label_10")self._lb_contri_1=self._panel:getUIByName("Label_9")
self._lb_level=self._panel:getUIByName("Label_level")self._lb_name=self._panel:getUIByName("Label_name")g.util.addLabelStroke(self._lb_name,ccc3(0,0,0))
self._lb_ability=self._panel:getUIByName("Label_ability")self._lb_line=self._panel:getUIByName("Label_leave")
self._lb_his_contri=self._panel:getUIByName("Label_contribution_add")self._img_icon_bg=self._panel:getUIByName("Image_icon_bg")
self._btn_check=self._panel:getUIByName("Button_check")self._btn_remove=self._panel:getUIByName("Button_remove")
self._btn_impeach=self._panel:getUIByName("Button_impeachment")self._btn_quit=self._panel:getUIByName("Button_quit")
self._img_gold_icon=self._panel:getUIByName("Image_icon")self._img_post_position=self._panel:getUIByName("Image_position")
self._btn_check:setTitleText(lang("PlunderNoticePanel_checkBtn"))self._btn_remove:setTitleText(lang("legion_remove"))
self._btn_impeach:setTitleText(lang("legion_impeachment"))self._btn_quit:setTitleText(lang("legion_quit"))
self._btn_check:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self._btn_remove:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
self._btn_impeach:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self._btn_quit:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
self._panel:addTouchBeginSoundMap(self:createTabSound())self:addNoter()end
function addNoter(self)regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_LEADER_UPDATE,self.updateCell,self)
end function getCostStrByContributeType(self,type)local cost_str=nil if type then local cost_data=g.databaseManager_TM.clanCrossServerReader:getBuildCostByType(type)
if cost_data then local cost_type=cost_data[1]local cost_num=cost_data[2]if cost_type and cost_num then
local cost_num_str=g.util.dealNumToWanStr(cost_num)cost_str=cost_num_str..g.priceIconFactory:getPriceNameByTypeAndID(cost_type)
end end end return cost_str end
function setData(self,data,index)super.setData(self,data,index)self._data=data self:updateCell()self:setUserHead()
end function updateCell(self)self:setAllBtnNotEnabled()if not self._data then return end local name=self._data["uname"]or" "
local server_id=self._data.server_id local serverName=string.format(".s%s",server_id%10000)self._lb_name:setText(name..serverName)
local level=self._data["level"]or" "self._lb_level:setText(tostring(level))local power=self._data["fight_force"]or 0
self._lb_ability:setText(" "..tostring(power))local total=self._data["sign_num"]or 0 self._lb_his_contri:setText(" "..tostring(total))
local contri_type=self._data["contri_type"]or 0 local contri_str=not self._data["can_sign"]local contri_posy=41
local contri_start_posx=340 if contri_str then self._lb_contri_1:setVisible(true)else self._lb_contri_1:setVisible(false)
end local online=tonumber(self._data["status"]or 0)local linestr=" "if LegionCrossServerConst.ON_LINE==online then
linestr=lang("legion_online")self._lb_line:setColor(ccc3(30,249,82))elseif LegionCrossServerConst.OFF_LINE==online then
local off_time=self._data["logoff_time"]local cur_time=g.timeManager:getServerTime()linestr=g.timeUtil:getFormatPassTime(cur_time-off_time)
self._lb_line:setColor(ccc3(0xbe,0xbe,0xbe))end self._lb_line:setText(linestr)local position=tonumber(self._data["member_type"])or 0
if position<1 or position>4 then position=3 end
local _privReader=g.databaseManager_TM.clanCrossServerPrivilegeReader
local _okPost,db_reader=pcall(_privReader.getInfoByPost,_privReader,position)
if not _okPost or type(db_reader)~="table"then
for _,_cand in ipairs({3,4,2,1})do
local _ok2,_r2=pcall(_privReader.getInfoByPost,_privReader,_cand)
if _ok2 and type(_r2)=="table"then db_reader=_r2 break end
end
db_reader=type(db_reader)=="table"and db_reader or{}
end local head_bg_paths={}
head_bg_paths[LegionCrossServerConst.LEADER]=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_juexingjin")
head_bg_paths[LegionCrossServerConst.VICE_LEADER]=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_juexingyin")
if LegionCrossServerConst.LEADER==tonumber(position)or LegionCrossServerConst.VICE_LEADER==tonumber(position)then
local path=head_bg_paths[tonumber(position)]self._img_gold_icon:loadTexture(path)self._img_gold_icon:setVisible(true)
else self._img_gold_icon:setVisible(false)end local post_path=db_reader["position_icon"]if post_path then
local post_path=string.format("%s%s",g.resPathConst.GameImage,post_path)self._img_post_position:loadTexture(post_path)
end local ismyself=false local pid=self._data["pid"]local server_id=self._data["server_id"]local onepos=ccp(680,70)
local twopos=ccp(680,95)local threepos=ccp(680,40)if pid~=nil and g.mainData_TM.userdata.pid~=nil and tostring(g.mainData_TM.userdata.pid)==tostring(pid)and
server_id~=nil and g.mainData_TM.userdata.server_id~=nil and(tonumber(server_id)or tostring(server_id))==(tonumber(g.mainData_TM.userdata.server_id)or tostring(g.mainData_TM.userdata.server_id))then
ismyself=true self._btn_quit:setTouchEnabled(true)self._btn_quit:setVisible(true)self._btn_quit:setPosition(onepos)
end local my_member_type=tonumber(g.mainData_TM.legionCrossServerData:getGuildMemberType())or 3 if my_member_type<1 or my_member_type>4 then my_member_type=3 end if not ismyself then if LegionCrossServerConst.LEADER==tonumber(position)then
self._btn_check:setTouchEnabled(true)self._btn_check:setVisible(true)self._btn_check:setPosition(twopos)
self._btn_impeach:setTouchEnabled(true)self._btn_impeach:setVisible(true)self._btn_impeach:setPosition(threepos)
else local cansubmemer=g.databaseManager_TM.clanCrossServerPrivilegeReader:canSubmember(my_member_type)if cansubmemer then
self._btn_check:setTouchEnabled(true)self._btn_check:setVisible(true)self._btn_check:setPosition(twopos)
self._btn_remove:setTouchEnabled(true)self._btn_remove:setVisible(true)self._btn_remove:setPosition(threepos)
else self._btn_check:setTouchEnabled(true)self._btn_check:setVisible(true)self._btn_check:setPosition(onepos)
end end end end function setAllBtnNotEnabled(self)self._btn_check:setTouchEnabled(false)self._btn_check:setVisible(false)
self._btn_remove:setTouchEnabled(false)self._btn_remove:setVisible(false)self._btn_impeach:setTouchEnabled(false)
self._btn_impeach:setVisible(false)self._btn_quit:setTouchEnabled(false)self._btn_quit:setVisible(false)
end function setUserHead(self)local pid=self._data.pid local server_id=self._data.server_id local utid=self._data.utid
if self and pid and utid then self._note_head_icon=string.format("%s_%s_%s",g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_ICON,pid,utid)
if not hasNotification(self._note_head_icon,self)then regNotification(self._note_head_icon,self.addHeadHandler,self)
end local quality=self._data["quality"]local dress_id=self._data["dress_id"]local image=g.userHeadManager_TM:getUserHead(pid,server_id,100,100,utid,self._note_head_icon,quality,dress_id)
self:addUserHead(image)local avatar_id=self._data.avatar_id or 0 self._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,avatar_id,
nil,g.priceTypeConst.TYPE_2)self._head_frame:setHeadFrameId(avatar_id,100)self._head_frame:setAnchorPoint(ccp(0.5,0.5))
self._img_icon_bg:addChild(self._head_frame)end end
function addHeadHandler(self,noter)self:addUserHead(noter.data)end
function addUserHead(self,image)if image and self._img_icon_bg then self:removeUserHead()self._img_icon=image
self._img_icon:ignoreAnchorPointForPosition(false)self._img_icon:setAnchorPoint(ccp(0.5,0.5))self._img_icon_bg:addNode(self._img_icon)
end end function removeUserHead(self)if self._img_icon then self._img_icon:removeFromParentAndCleanup(true)
self._img_icon=nil end if self._head_frame then self._head_frame:dispose()self._head_frame:removeFromParentAndCleanup(true)
end self._head_frame=nil end function setSelected(self)end
function cancelSelected(self)end
function checkHandler(self)self._proxy:doCheck(self._data)end
function impeachmentHandler(self)self._proxy:doImpeachment()end
function quitHandler(self)local tip=lang("legion_user_quit_legion")local sure_callback=function()self._proxy:doQuit(self._data)end
local data={cancelCb=nil,sureCb=sure_callback,tip1=tip,tip2="",spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),sureBtnText=lang("ok")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,data)
end function removeHandler(self)local sure_callback=function()self._proxy:doRemove(self._data.server_id,self._data.pid)end
local data={cancelCb=nil,sureCb=sure_callback,tip1=string.format(lang("legion_remove_member_tip"),self._data["uname"]),
tip2="",spendNum=0,title=lang("prompt"),cancelBtnText=lang("cancel"),sureBtnText=lang("ok")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,data)
end function createEventTable(self)local t={}t["Button_check"]=function()self:checkHandler()end t["Button_impeachment"]=function()self:impeachmentHandler()end
t["Button_quit"]=function()self:quitHandler()end t["Button_remove"]=function()self:removeHandler()end
return t end function createTabSound(self)local t={}t["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
t["Button_impeachment"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Button_quit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
t["Button_remove"]=g.soundConst.SOUND_UI_NORMAL_CLICK return t end
end end,true)
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerMemberPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerMemberProxy=_RT"legionCrossServer.info.LegionCrossServerMemberProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerMemberCell=_RT"legionCrossServer.info.LegionCrossServerMemberCell"
LegionCrossServerApplyCell=_RT"legionCrossServer.info.LegionCrossServerApplyCell"
TabButtonList=_RU"TabButtonList"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_proxy=nil
_cur_type=nil
_member_type="member"
_apply_type="apply"
_member_list=nil
_apply_list=nil
_member_send_server=nil
_apply_send_server=nil
_B(_M,"dispose",6141)
_BT(_M,"removeNoter",6718)
function addNoter(a)
regNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETMEMBERLIST,a.updateList,a)
regNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETAPPLYLIST,a.updateList,a)
regNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_KICKMEMBER,a.removeMemberList,a)
regNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_AGREEAPPLY,a.agreeApplyList,a)
regNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSEAPPLY,a.refuseApplyList,a)
regNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,a.updateMemberType,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a.updateRedState,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_CLEAR_APPLY,a.clearApplyList,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_IMPEACH,a.updateList,a)
end
_B(_M,"ctor",5631,"dataReady",2521)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_memberlist_tm")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._listview=a._panel:getUIByName("ListView_memberlist")
a._listview:setTouchEnabled(true)
a._btn_member=a._panel:getUIByName("Button_member")
a._btn_apply=a._panel:getUIByName("Button_apply")
a._btn_member:setTitleText(lang("legion_member_list"))
a._btn_apply:setTitleText(lang("legion_apply_list"))
a._img_apply_red=a._panel:getUIByName("Image_red")
a._img_apply_red:setVisible(false)
a._lb_num_name=a._panel:getUIByName("Label_guild_num")
a._lb_onlin_num=a._panel:getUIByName("Label_guild_member")
a._lb_num_limit=a._panel:getUIByName("Label_guild_limit")
a._lb_impeach_name=a._panel:getUIByName("Label_guild_impeach")
a._lb_impeach_limit=a._panel:getUIByName("Label_guild_impeach_limit")
a._lb_impeach=a._panel:getUIByName("Label_guild_impeach_num")
a._lb_impeach_name:setText(string.format("%s:",lang("legion_impeach_number")))
g.util.addLabelStroke(a._lb_num_name)
g.util.addLabelStroke(a._lb_onlin_num)
g.util.addLabelStroke(a._lb_num_limit)
g.util.addLabelStroke(a._lb_impeach_name)
g.util.addLabelStroke(a._lb_impeach)
g.util.addLabelStroke(a._lb_impeach_limit)
local b=g.databaseManager_TM.clanCrossServerReader:getImpeachLimit()
a._lb_impeach_limit:setText(string.format("/%d",b))
a._btn_refuse=a._panel:getUIByName("Button_refuse")
a._btn_refuse:setTitleText(lang("legion_refuse_all"))
a._btn_refuse:enableTitleStroke(ccc3(0,0,0),1,true)
a._btn_refuse:setVisible(false)
a.tabButtons=TabButtonList:new()
local c={}
c[a._btn_member]=function()a:memberHandler()end
c[a._btn_apply]=function()a:applyHandler()end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a._btn_member)
a.tabButtons:setAllDefaultSound()
a._list_adapter=nil
a:updateList()
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"updateList",7683)
_BT(_M,"updateTypeLayer",7842,"updateImpeach",5747)
_B(_M,"scrollingEvent",7423,"removeMemberList",4631,"agreeApplyList",5324,"refuseApplyList",4630,"clearApplyList",3872,"updateMemberType",6548)
_BT(_M,"updateRedState",2439)
_B(_M,"memberHandler",2728,"applyHandler",4347,"refuseHandler",522,"createEventTable",2633,"createTabSound",1964)
_BT(_M,"getName",449) end)
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerMemberProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")FormationProxy=require("game.game_TM.modules_TM.formation.FormationProxy")
network=require("system.Network")_removeIndex=nil _member_offSet=0 _apply_Offset=0 _all_member_num=nil
_cur_server_member_num=nil _all_apply_num=nil PGGE_REQUEST_NUM=g.databaseManager_TM.clanCrossServerReader:getMaxClanMember()
function ins(self)_ins=_ins or self:new()return _ins end
function cotr(self)super.ctor(self)end
function _moduleRequestMethodName(self)return g.netConst_TM.CS_LEGION_CROSS_SERVER_GETMEMBERLIST end
function essentialData(self)return g.mainData_TM.friendData and{g.mainData_TM.friendData}or{}end
function _moduleRequestArgs(self)return{0,PGGE_REQUEST_NUM}end
function parseData(self,data)if"not_In_Guild"==data then g.mainData_TM.legionCrossServerData:quitLegion()
else g.mainData_TM.legionCrossServerMemberData:resetData()g.mainData_TM.legionCrossServerMemberData:updateMemberList(data.data)
g.mainData_TM.legionCrossServerMemberData:setAllMemberNum(data.count)self._apply_Offset=0 self._all_apply_num=nil
self._all_member_num=tonumber(data.count)self._member_offSet=tonumber(data.offset)+PGGE_REQUEST_NUM self._cur_server_member_num=0
end end function showReturnMessage(self,ret)if ret=="processed"then g.alertSuspend:showAlert(lang("translate_3581"))
elseif ret=="no privilege"then g.alertSuspend:showAlert(lang("translate_3582"))elseif ret=="try again"then
g.alertSuspend:showAlert(lang("translate_3583"))elseif ret=="joined"then g.alertSuspend:showAlert(lang("translate_3584"))
elseif ret=="wrongId"then g.alertSuspend:showAlert(lang("translate_3585"))elseif ret=="joincd"then g.alertSuspend:showAlert(lang("translate_3586"))
elseif ret=="leader"then g.alertSuspend:showAlert(lang("translate_3587"))elseif ret=="kick leader"then g.alertSuspend:showAlert(lang("translate_3588"))
elseif ret=="vice_kick_vice"then g.alertSuspend:showAlert(lang("translate_3589"))elseif ret=="no_guild"then
g.alertSuspend:showAlert(lang("translate_3590"))elseif ret=="rob grain"then g.alertSuspend:showAlert(lang("translate_4041"))
else return false end return true end
function newPageMember(self)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return end if self._member_offSet<self._all_member_num then g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETMEMBERLIST,
function(ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()return end
self:newPageMemberParse(ret)end,{self._member_offSet,PGGE_REQUEST_NUM})end end
function newPageMemberParse(self,data)g.mainData_TM.legionCrossServerMemberData:updateMemberList(data.data)
g.mainData_TM.legionCrossServerMemberData:setAllMemberNum(data.count)self._all_member_num=tonumber(data.count)
self._member_offSet=tonumber(data.offset)+PGGE_REQUEST_NUM sendNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETMEMBERLIST)
end function doApplyList(self)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return end local send=false if not self._all_apply_num then send=true elseif self._apply_Offset<self._all_apply_num then
send=true end if send then g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETAPPLYLIST,
function(ret,args)self:applyListResponse(ret,args)end,{self._apply_Offset,PGGE_REQUEST_NUM})end end
function applyListResponse(self,ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end g.mainData_TM.legionCrossServerMemberData:updateApplyList(ret.data)g.mainData_TM.legionCrossServerMemberData:setAllApplyNum(ret.count)
self._all_apply_num=tonumber(ret.count)self._apply_Offset=tonumber(ret.offset)+PGGE_REQUEST_NUM
sendNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETAPPLYLIST)end
function getMemberList(self)return g.mainData_TM.legionCrossServerMemberData:getMemberList()end
function getApplyList(self)return g.mainData_TM.legionCrossServerMemberData:getApplyList()end
function getRemoveIndex(self)return self._removeIndex end
function getMemberOffSet(self)return self._member_offSet end
function getApplyOffSet(self)return self._apply_Offset end
function doCheck(self,data)if data then g.moduleManager.open(g.panelNameConst_TM.legionCrossServerCheckMemberPanel,data)
end end function doImpeachment(self)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_IMPEACH,
function(ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()elseif"ok"==ret then
g.alertSuspend:showAlert(lang("legion_impeachment_tips"))elseif"impeachSelf"==ret then g.alertSuspend:showAlert(lang("legion_cannot_impeach_self"))
elseif"haveImpeached"==ret then g.alertSuspend:showAlert(lang("legion_have_impeached"))elseif"timeNotArrive"==ret then
g.alertSuspend:showAlert(lang("legion_cannot_impeach"))else self:showReturnMessage(ret)end end)end
function doQuit(self)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return end if self:checkIsBattleTime()then g.alertSuspend:showAlert(lang("legion_cannot_quit_while_battle"))
return end if self:checkIsCrossBattleTime()then g.alertSuspend:showAlert(lang("translate_1554"))return
end local my_member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()local send_server=g.netConst_TM.CS_LEGION_CROSS_SERVER_QUIT
if LegionCrossServerConst.LEADER==my_member_type then if self._all_member_num>1 then g.alertSuspend:showAlert(lang("legion_leader_quit_tips"))
return end send_server=g.netConst_TM.CS_LEGION_CROSS_SERVER_DISMISS end g.network:sendMsg(send_server,function(ret,args)
self:quitResponse(ret,args)end)end
function quitResponse(self,ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return elseif"guildWarTime"==ret then g.alertSuspend:showAlert(lang("legion_cannot_quit_while_battle"))
return elseif"warOn"==ret then g.alertSuspend:showAlert(lang("translate_4405"))return elseif"crazyWarOn"==ret then
g.alertSuspend:showAlert(lang("translate_4406"))return elseif"inMonthWar"==ret then g.alertSuspend:showAlert(lang("translate_4407"))
return elseif"inWeekWar"==ret then g.alertSuspend:showAlert(lang("translate_3672"))return elseif"inMonthCrazyWar"==ret then
g.alertSuspend:showAlert(lang("translate_3904"))return elseif"inWeekCrazyWar"==ret then g.alertSuspend:showAlert(lang("translate_3672"))
return elseif"inClanBattle"==ret then g.alertSuspend:showAlert(lang("translate_4042"))return elseif"bossMatched"==ret then
g.alertSuspend:showAlert(lang("translate_4408"))return elseif"inWar"==ret then g.alertSuspend:showAlert(lang("translate_4409"))
return elseif"ok"==ret then local quittime=g.timeManager:getServerTime()local cdtime=g.databaseManager_TM.clanCrossServerReader:getCD()
local rejointiem=quittime+tonumber(cdtime)g.mainData_TM.legionCrossServerData:setGuildJoinCD(rejointiem)g.mainData_TM.legionCrossServerData:quitLegion()
else self:showReturnMessage(ret)return end end
function doRemove(self,server_id,pid)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return end if self:checkIsBattleTime()then g.alertSuspend:showAlert(lang("legion_cannot_remove_while_battle"))
return end if self:checkIsCrossBattleTime()then g.alertSuspend:showAlert(lang("translate_1555"))return
end local max_remove_number=g.databaseManager_TM.clanCrossServerReader:getMaxRemoveMember()local cur_remvoe_number=g.mainData_TM.legionCrossServerData:getGuildRemoveNumber()
if cur_remvoe_number and cur_remvoe_number>=max_remove_number then g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_KICKMEMBER,
function(ret)self:doRemoveResponse(ret,{server_id,pid})end,{server_id,pid})end
function doRemoveResponse(self,ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end if"guildWarTime"==ret then g.alertSuspend:showAlert(lang("legion_cannot_remove_while_battle"))
return end if"warOn"==ret then g.alertSuspend:showAlert(lang("translate_3673"))return end if"crazyWarOn"==ret then
g.alertSuspend:showAlert(lang("translate_3905"))return end if self:showReturnMessage(ret)then return end
if"kick_num_limit"==ret then local max_remove_number=g.databaseManager_TM.clanCrossServerReader:getMaxRemoveMember()
g.mainData_TM.legionCrossServerData:setGuildRemoveNumber(max_remove_number)g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return end if"ok"==ret or"other_not_In_Guild"==ret then if"ok"==ret then g.mainData_TM.legionCrossServerData:addGuildRemoveNumber(1)
end local server_id=args[1]local pid=args[2]self:handleRemoveMember(server_id,pid)end end
function checkCanAgreeApply(self)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return end if self:checkIsBattleTime()then g.alertSuspend:showAlert(lang("legion_cannot_add_while_battle"))
return end local my_member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()local canadd=g.databaseManager_TM.clanCrossServerPrivilegeReader:canAddmember(my_member_type)
if canadd then return true else g.alertSuspend:showAlert(lang("legion_agree_apply_tips"))return end end
function doAgreeApply(self,data)if self:checkCanAgreeApply()then g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_AGREEAPPLY,
function(ret)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()return end self:agreeApplyResponse(ret,data)
end,{data.qid})end end function agreeApplyResponse(self,ret,data)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end local pid=data.pid local server_id=data.server_id local need_update=true if"userHaveJoined"==ret then
local removeIndex=g.mainData_TM.legionCrossServerMemberData:removeApplyList(server_id,pid)self._removeIndex=removeIndex
g.alertSuspend:showAlert(lang("legion_user_have_legion"))elseif"exceed"==ret then need_update=false g.alertSuspend:showAlert(lang("legion_member_limit"))
elseif"guildWarTime"==ret then need_update=false g.alertSuspend:showAlert(lang("legion_cannot_add_while_battle"))
elseif"ok"==ret then local removeIndex=g.mainData_TM.legionCrossServerMemberData:addMemberList(server_id,pid)
self._all_member_num=self._all_member_num+1 self._removeIndex=removeIndex elseif"try again"==ret then
need_update=false g.alertSuspend:showAlert(lang("translate_3583"))else self:showReturnMessage(ret)local removeIndex=g.mainData_TM.legionCrossServerMemberData:removeApplyList(server_id,pid)
self._removeIndex=removeIndex end if need_update then self._all_apply_num=self._all_apply_num-1
sendNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_AGREEAPPLY)end end
function checkCanRefuseApply(self)if not g.mainData_TM.legionCrossServerData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return end local my_member_type=g.mainData_TM.legionCrossServerData:getGuildMemberType()local canadd=g.databaseManager_TM.clanCrossServerPrivilegeReader:refuseMember(my_member_type)
if canadd then return true else g.alertSuspend:showAlert(lang("legion_refuse_apply_tips"))return end end
function dorefuseApply(self,data)if self:checkCanRefuseApply()and data then g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSEAPPLY,
function(ret)self:refuseApplyResponse(ret,data)end,{data.qid})end end
function refuseApplyResponse(self,ret,data)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end if"try again"==ret then g.alertSuspend:showAlert(lang("translate_3583"))return else self:showReturnMessage(ret)
end local server_id=data.server_id local pid=data.pid local removeIndex=g.mainData_TM.legionCrossServerMemberData:removeApplyList(server_id,pid)
self._all_apply_num=self._all_apply_num-1 self._removeIndex=removeIndex sendNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSEAPPLY)
end function dorefuseAllApply(self)if self:checkCanRefuseApply()then g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSEALLAPPLY,
function(ret,args)self:refuseAllApplyResponse(ret,args)end,{})end end
function refuseAllApplyResponse(self,ret,args)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return elseif"ok"==ret then self._apply_Offset=0 g.mainData_TM.legionCrossServerMemberData:clearApplyList()
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_CLEAR_APPLY)elseif"failed"==ret then g.mainData_TM.legionCrossServerMemberData:clearApplyList()
self._apply_Offset=0 self:doApplyList()else self:showReturnMessage(ret)end end
function getAppointPrivilege(self,mypost,topost)if mypost and topost then local iscan=false local fun1=function(post)
if LegionCrossServerConst.LEADER==post then return LegionCrossServerConst.LEADER end end local fun2=function(post)
if g.databaseManager_TM.clanCrossServerPrivilegeReader:canAppointViceLeader(post)then return LegionCrossServerConst.VICE_LEADER
end end local fun3=function(post)if g.databaseManager_TM.clanCrossServerPrivilegeReader:canAppointElders(post)then
return LegionCrossServerConst.ELDERS end end local fun4=function(post)if g.databaseManager_TM.clanCrossServerPrivilegeReader:canAppointMember(post)then
return LegionCrossServerConst.ORDINARY_MEMBER end end local can_apoint_post={fun1(mypost),fun2(mypost),fun3(mypost),fun4(mypost)}
for k,cur_post in pairs(can_apoint_post)do if cur_post and topost==cur_post then iscan=true end end
return iscan end end function addFriend(self,uid)end
function appointPanel(self,data)local mypost=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local topost=data["member_type"]local canopen=self:getAppointPrivilege(mypost,topost)if canopen then g.moduleManager.open(g.panelNameConst_TM.legionCrossServerAppointPanel,data)
else g.alertSuspend:showAlert(lang("legion_appoint_tips"))end end
function doFight(self,data,callback,callinstance)require("game.game_TM.modules_TM.friend.FriendProxy"):ins():onTestAllPlatformPk(data.server_id,data.pid,data,function()
if callback then callback(callinstance)end end)end
function doCheckFormation(self,data)local serverId,pid,uid=data["server_id"],data["pid"],data["uid"]g.network:sendMsg(g.netConst_TM.CS_RANKLIST_FULL_FORMATION,function(ret,args)
local heroFormationInfo=HeroFormationInfo:new()heroFormationInfo:init(ret)local a=FormationProxy:ins()a.heroFormationInfo=heroFormationInfo
g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,{["ban_touch_all"]=true},true)end,{serverId,pid,uid})
end function checkCanApoint(self,topost,data)if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))return end if self:checkIsBattleTime()then g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))
return end if self:checkIsCrossBattleTime()then if data.member_type==LegionCrossServerConst.VICE_LEADER then
g.alertSuspend:showAlert(lang("translate_1556"))return end end local mypost=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local his_pos=tonumber(data.member_type or 0)if his_pos==topost then g.alertSuspend:showAlert(lang("legion_the_same_post"))
return end if LegionCrossServerConst.LEADER==topost then if LegionCrossServerConst.LEADER==mypost then if self:checkIsCrossBattleTime()then
g.alertSuspend:showAlert(lang("translate_1557"))return end return true else g.alertSuspend:showAlert(lang("legion_reset_leader_tips"))
return end elseif LegionCrossServerConst.VICE_LEADER==topost then local allow=g.databaseManager_TM.clanCrossServerPrivilegeReader:canAppointViceLeader(mypost)
if allow then return true else g.alertSuspend:showAlert(lang("legion_appoint_vice_leader_tips"))return
end elseif LegionCrossServerConst.ELDERS==topost then local allow=g.databaseManager_TM.clanCrossServerPrivilegeReader:canAppointElders(mypost)
if allow then return true else g.alertSuspend:showAlert(lang("legion_appoint_elders_tips"))return end
elseif LegionCrossServerConst.ORDINARY_MEMBER==topost then local allow=g.databaseManager_TM.clanCrossServerPrivilegeReader:canAppointViceLeader(mypost)
if allow then return true else g.alertSuspend:showAlert(lang("legion_demote_member_tips"))return end end
end function resetLeader(self,topost,data)if topost and data then if not self:checkCanApoint(topost,data)then
return end if data and data.server_id and data.pid then g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_TRANSPRESIDENT,
function(ret,args)self:resetLeaderResponse(ret,data)end,{data.server_id,data.pid})end end end
function resetLeaderResponse(self,ret,data)local server_id=data.server_id local pid=data.pid local sucess=false
if"ok"==ret then sucess=true elseif"other_not_In_Guild"==ret then self:handleRemoveMember(server_id,pid)
elseif"guildWarTime"==ret then g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))end if sucess then
local str=string.format("%s%s",lang("legion_reset_leader"),lang("success"))g.alertSuspend:showAlert(str)
local noter=g.mainData_TM.legionCrossServerMemberData:resetLeader(server_id,pid)g.moduleManager.close(g.panelNameConst_TM.legionCrossServerAppointPanel)
g.moduleManager.close(g.panelNameConst_TM.legionCrossServerCheckMemberPanel)sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_LEADER_UPDATE)
end end function appointMemberType(self,member_type,data)if data and data.pid and data.server_id and member_type then
local pid=data.pid local server_id=data.server_id if not self:checkCanApoint(member_type,data)then return
end g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,
function(ret,args)self:appointResponse(ret,data,member_type)end,{server_id,pid,member_type})end end
function appointResponse(self,ret,data,member_type)if"not_In_Guild"==ret then g.mainData_TM.legionCrossServerData:quitLegion()
return end local update=true local noter={}local pid=data.pid local server_id=data.server_id if"ok"==ret then
noter=g.mainData_TM.legionCrossServerMemberData:appointMemberType(member_type,server_id,pid)elseif"type_same"==ret then
noter=g.mainData_TM.legionCrossServerMemberData:appointMemberType(member_type,server_id,pid)elseif"type_max"==ret then
g.alertSuspend:showAlert(lang("legion_member_type_is_max"))update=false elseif"other_not_In_Guild"==ret then
g.alertSuspend:showAlert(lang("legion_user_exit_legion"))self:handleRemoveMember(server_id,pid)update=false
elseif"guildWarTime"==ret then g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))update=false
else self:showReturnMessage(ret)update=false end if update then g.alertSuspend:showAlert(lang("legion_appoint_success"))
g.moduleManager.close(g.panelNameConst_TM.legionCrossServerAppointPanel)g.moduleManager.close(g.panelNameConst_TM.legionCrossServerCheckMemberPanel)
sendNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,{noter,data})end end
function handleRemoveMember(self,server_id,pid)if server_id and pid then local removeIndex=g.mainData_TM.legionCrossServerMemberData:removeMemberList(server_id,pid)
if removeIndex>0 then self._all_member_num=self._all_member_num-1 end self._removeIndex=removeIndex
sendNotification(g.netConst_TM.CS_LEGION_CROSS_SERVER_KICKMEMBER)end end
function checkIsBattleTime(self)local is_close=g.mainData_TM.userdata.guildwar_close return false end
function checkIsCrossBattleTime(self)return false end
end end,true)
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerPositionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_position_tm")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._btn_position=a._panel:getUIByName("Button_position")
a._btn_position:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",3134,"updateCell",6251,"positionHandler",870,"createEventTable",2630,"createTabSound",1960) end)
_R("game/game_TM/modules_TM/legionCrossServer/join/LegionCrossServerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerJoinProxy=_RT"legionCrossServer.join.LegionCrossServerJoinProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_panel=nil
_is_max_num=nil
_B(_M,"dispose",1647)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossServerJoinProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_cross_server_preview_tm")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:getUIByName("Label_member_name"):setText(string.format("%s:",lang("leion_member")))
a._btn_apply=a._panel:getUIByName("Button_add")
a._btn_apply:setTitleText(lang("legion_apply"))
a._btn_apply:enableTitleStroke(ccc3(0,0,0),1,true)
a._lb_name=a._panel:getUIByName("Label_clan_name")
a._lb_level=a._panel:getUIByName("Label_level")
a._lb_leader=a._panel:getUIByName("Label_clanleader")
a._lb_member=a._panel:getUIByName("Label_clanmember")
a._lb_max_member=a._panel:getUIByName("Label_maxNum")
a._lb_des=a._panel:getUIByName("Label_clandeclaration")
a._img_icon=a._panel:getUIByName("Image_icon")
if g.mainData_TM.legionCrossServerData:getGuildID()then
a._btn_apply:setVisible(false)
a._btn_apply:setTouchEnabled(false)
end
end
_B(_M,"setData",3760)
function updateCell(a,b)
a._data=b
if not b then
return
end
local c=a._data["member_num"]
local d=a._data["member_limit"]
if c>=d then
a._is_max_num=true
end
a._lb_leader:setText(a._data["leader_name"])
a._lb_member:setText(c.."/")
a._lb_max_member:setText(d)
a._lb_des:setText(a.data["slogan"])
a._lb_name:setText(a._data["guild_name"])
a._lb_level:setText(tostring(a._data["guild_level"]))
local e=a._data["isApplied"]
if not g.mainData_TM.legionCrossServerData:getGuildID()then
if e then
a:setSelected()
else
a:cancelSelected()
end
end
local f=tonumber(a._data["guild_icon"]or 0)
local h=g.databaseManager.clanIconReader:getIconPathById(f)
if h then
a._img_icon:loadTexture(h)
end
end
_B(_M,"setSelected",3810,"cancelSelected",3809,"applyHandler",4067)
_BT(_M,"applyCallBack",7058)
_B(_M,"createEventTable",2595,"createTabSound",1917) end)
_R("game/game_TM/modules_TM/legionCrossServer/join/LegionCrossServerJoinPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerJoinProxy=_RT"legionCrossServer.join.LegionCrossServerJoinProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerCell=_RT"legionCrossServer.join.LegionCrossServerCell"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_proxy=nil
_list_send_server=nil
_search_send_server=nil
_type=nil
_list_type="list_type"
_search_type="search_type"
_BT(_M,"dispose",6942,"removeNoter",2369,"addNoter",3445)
_B(_M,"ctor",5307)
_BT(_M,"dataReady",6060)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_list_tm")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._img_bg=a._panel:getUIByName("Image_7")
g.selfAdaptationBgUtil.setLayoutScaleX(a._img_bg)
a._btn_search=a._panel:getUIByName("Button_search")
a._btn_search:enableTitleStroke(ccc3(0,0,0),1,true)
a._btn_found=a._panel:getUIByName("Button_found")
a._listview=a._panel:getUIByName("ListView_clan_list")
a._listview:setTouchEnabled(true)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,LegionCrossServerCell,135,5)
a:resetList()
a._list_adapter:regScorllViewEventCb(a.scrollingEvent,a)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:updateLayout()
end
_BT(_M,"updateLayout",8237)
_B(_M,"scrollingEvent",7635,"resetList",2136,"resetSearchList",2138)
_BT(_M,"searchHandler",6596)
_B(_M,"closeHandler",143)
_BT(_M,"foundHandler",1157)
_B(_M,"createEventTable",4204,"createTabSound",3373)
_BT(_M,"getName",448) end)
_R("game/game_TM/modules_TM/legionCrossServer/join/LegionCrossServerJoinProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_ins=nil
_all_list=nil
_search_list=nil
_list_Offset=0
_search_Offset=0
_all_list_num=0
_all_search_num=0
_B(_M,"ins",951,"ctor",223)
_BT(_M,"_moduleRequestMethodName",314)
_B(_M,"_moduleRequestArgs",691)
_BT(_M,"essentialData",685)
_B(_M,"parseData",5279)
_BT(_M,"listServeParse",5706)
function sendListServer(a)
if a._list_Offset<a._all_list_num then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETGUILDLIST,
function(b,c)
a:listServeParse(b)
end,
{a._list_Offset,LegionCrossServerConst.PGGE_REQUEST_NUM})
end
end
function doApply(a,b,c,d)
if g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_legion"))
return
end
local e=g.mainData_TM.legionCrossServerData:getGuildJoinCD()
local f=g.timeManager:getServerTime()
if f>e then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_APPLY,
function(a,b)
d(c,a,b)
end,
{b.guild_id})
else
local h=e-f
local i=math.ceil(h/3600)
g.alertSuspend:showAlert(string.format(lang("legion_quit_cdtime_tips"),i))
end
end
function doSearch(a,b)
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SEARCHGUILD,
function(b,c)
a:seachResponse(b,c)
end,
{0,LegionCrossServerConst.PGGE_REQUEST_NUM,b})
end
_BT(_M,"seachResponse",5828)
function newPageSearch(a,b)
if a._search_Offset<a._all_search_num then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SEARCHGUILD,
function(b,c)
a:newPageSearchResponse(b,c)
end,
{a._search_Offset,LegionCrossServerConst.PGGE_REQUEST_NUM,b})
end
end
_BT(_M,"newPageSearchResponse",5181)
_B(_M,"getAllList",41,"getSearchList",70,"getListOffSet",59,"getSearchOffSet",69,"getIndexByGuildId",4892,"addDataToList",6088) end)
_R("game/game_TM/modules_TM/legionCrossServer/rename/LegionCrossServerRenameProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData_TM.legionCrossServerRenameData}end
function sendGetReward(a,b,c)
g.network:sendMsg(
g.netConst_TM.CS_LEGIONCROSS_SERVER_RENAME_RECV_REWARD,
function(a,d)
if a=="ok"then
b:setGetGet(true)
g.rewardManager_TM:addRewardsByFixTb(b.db.Reward,false)
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,b.db.Reward)
g.mainData_TM.legionCrossServerRenameData:updateRedState()
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_GET_REWARD)
if c then
c()
end
elseif a=="close"then
g.alertSuspend:showAlert(lang("translate_4309"))
end
end,
{b.id}
)
end end)
_R("game/game_TM/modules_TM/legionCrossServer/rename/cell/RenameMainCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerRenameProxy=_RT"legionCrossServer.rename.LegionCrossServerRenameProxy"
RewardCell=_RT"legionCrossServer.rename.cell.RewardCell"
_B(_M,"ctor",2417,"getProxy",240)
function createEventTable(a)
local b={}
b["Button_get"]=function()
local b=g.mainData_TM.legionCrossServerRenameData.sameNum
local c=a.data:getRewardState(b)
if c~=a.data.RewardState.CAN_RECEIVE then
return
end
a.proxy:sendGetReward(a.data)
end
return b
end
_B(_M,"createTabSound",1945)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clan_cross_server_clanRename_cell_tm")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
a.data=b
g.util.addLabelStrokeHex(a.Label_get,"9a321e",2)
a:initListView()
a:updateCell()
a:setReNodeState()
end
function updateCell(a)
a.Label_condition_des:setText(string.format(lang("translate_4480"),a.data.db.num))
local b=g.mainData_TM.legionCrossServerRenameData.sameNum
local c=(b>=a.data.db.num)and a.data.db.num or b
if(b>=a.data.db.num)then
a.Label_progressNum:setColor(ccc3(22,134,7))
else
a.Label_progressNum:setColor(ccc3(241,21,21))
end
a.Label_progressNum:setText(string.format("%d/%d",c,a.data.db.num))
a:refreshListView()
a:refreshBtnState()
end
function refreshBtnState(a)
local b=g.mainData_TM.legionCrossServerRenameData.sameNum
local c=a.data:getRewardState(b)
local d=c==a.data.RewardState.RECEIVED
local e=c==a.data.RewardState.CAN_RECEIVE
a.Image_claimed:setVisible(d)
a.Button_get:setVisible(not d and e)
a.Image_incomplete:setVisible(not d and not e)
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward_show,nil,60,0,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
end
function cellCreaterFunc(a)
local b=RewardCell:new()
b:setCellType("RewardCell")
return b
end
function refreshListView(a)local b=a.data.db.Reward a._listViewAdapter:resetData(b)end
function setReNodeState(a)a.Image_red:setVisible(a.data:isShowRedPoint())end
_B(_M,"dispose",2941) end)
_R("game/game_TM/modules_TM/legionCrossServer/rename/cell/RenameMemberCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerRenameProxy=_RT"legionCrossServer.rename.LegionCrossServerRenameProxy"
_B(_M,"ctor",2417,"getProxy",240,"createEventTable",533,"createTabSound",533)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clan_cross_server_clanRename_name_tm")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)a.data=b a:updateCell()end
function updateCell(a)a.Label_name:setText(a.data)end
_B(_M,"dispose",224) end)
_R("game/game_TM/modules_TM/legionCrossServer/rename/cell/RewardCell",function(...) module(...,_SM"activity.actVip.ActivityVipItem",_PS)
_B(_M,"ctor",223)
function createIcon(a,b)
if a._icon==nil then
if b[1]==26 then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_1,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
else
a._icon=g.priceIconFactory_TM:createIconByTable(b,g.priceTypeConst.TYPE_1,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
end
a:addChild(a._icon)
a._icon:setPosition(ccp(0,11))
if a._icon.setNumFontSize then
a._icon:setNumFontSize(14)
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end end)
_R("game/game_TM/modules_TM/legionCrossServer/rename/panel/LegionCrossServerRenamePanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerRenameProxy=_RT"legionCrossServer.rename.LegionCrossServerRenameProxy"
RenameMainCell=_RT"legionCrossServer.rename.cell.RenameMainCell"
RenameMemberCell=_RT"legionCrossServer.rename.cell.RenameMemberCell"
function getName(a)return g.panelNameConst_TM.legionCrossServerRenameActPanel end
function ctor(a,b,c)
super.ctor(a)
a.proxy=LegionCrossServerRenameProxy:ins()
g.mainData_TM.legionCrossServerRenameData:resetState()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",2357)
function addNoter(a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_UPDATE_NAMELIST,a.refreshPanel,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_GET_REWARD,a.refreshListView,a)
end
function removeNoter(a)
if hasNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_UPDATE_NAMELIST,a)then
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_UPDATE_NAMELIST,a)
end
if hasNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_GET_REWARD,a)then
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_GET_REWARD,a)
end
end
_B(_M,"loadRes",2,"removeRes",2)
function createTabEvent(a)
local b={}
b["Button_goto_rename"]=function()
if g.mainData_TM.userdata.changeName_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2215"),lang("friend_18"),nil)
return
end
g.moduleManager.open(g.panelNameConst_TM.userChangeNamePanel)
end
b["Button_close"]=function()
a:close()
end
return b
end
function createTabSound(a)
local b={}
b["Button_goto_rename"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
return b
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_clan_cross_server_clanRename_tm")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initPanel()
end
function initPanel(a)
a:initListView()
a:refreshPanel()
g.util.addLabelStrokeHex(a.Label_time,"4d341b",2)
g.util.addLabelStrokeHex(a.Label_goto,"9a321e",2)
end
function startTime(a)
local b=g.mainData_TM.legionCrossServerRenameData:getActRemainTime()
a:_lessTimerComplete1()
if b>0 then
a.time_LblAdapter=LessTimeLabelAdapter:new()
a.time_LblAdapter:regInfo(a.Label_time_num,a._cdTimeUpdate,a,a._lessTimerComplete1,a)
a.time_LblAdapter:setLessTime(b)
end
end
function _cdTimeUpdate(a,b)
if b>0 then
return string.format("%s",g.timeUtil:getDayTimeStringBySecond(b))
end
end
_B(_M,"_lessTimerComplete1",2131)
function refreshPanel(a)a:refreshListView()a:refreshMemberListView()end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,107,5,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
a._listViewAdapter_member=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_member:regUI(a.ListView_member_show,nil,30,3,1)
a._listViewAdapter_member:regCellCreater(a.cellCreaterMemberFunc,a)
end
function cellCreaterFunc(a)
local b=RenameMainCell:new()
b:setCellType("RenameMainCell")
return b
end
function cellCreaterMemberFunc(a)
local b=RenameMemberCell:new()
b:setCellType("RenameMemberCell")
return b
end
function refreshListView(a)
local b=g.mainData_TM.legionCrossServerRenameData.sameNum
local c=g.mainData_TM.legionCrossServerRenameData:getAllDtos()
table.sort(c,function(a,c)
local d=a:getRewardState(b)or 10
local e=c:getRewardState(b)or 10
if d~=e then
return(a:getRewardState(b)or 0)<(c:getRewardState(b)or 0)
else
return a.id<c.id
end
end)
a._listViewAdapter:resetData(c)
end
function refreshMemberListView(a)
local b=g.mainData_TM.legionCrossServerRenameData.sameList
a._listViewAdapter_member:resetData(b)
end
function dispose(a)
a:removeNoter()
a:removeRes()
a:_lessTimerComplete1()
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/legionCrossServer/setting/LegionCrossServerIconChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
_isSelect=nil
_index=nil
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=LegionCrossServerProxy:ins()
a.panel=g.baseJsonUI:new("UI_clan_cross_server_sign_item_tm")
a.img_icon=a.panel:getUIByName("Image_icon")
a.img_sign=a.panel:getUIByName("Image_choose")
a.tfd_needlv=a.panel:getUIByName("Label_openLevel")
a.lb_shadow=a.panel:getUIByName("Image_2")
a.tfd_needlv:setVisible(false)
a.lb_shadow:setVisible(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a._isSelect=false
a.img_icon:setTouchEnabled(true)
a.img_icon:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
_B(_M,"selected",7176,"cancleSelect",3776)
function setData(a,b,c)
a.my_iconid=g.mainData_TM.legionCrossServerData:getGuildIconId()
a.my_iconlv=g.mainData_TM.legionCrossServerData:getGuildLevel()
super.setData(a,b,c)
a._data=g.databaseManager.clanIconReader:getRowById(b)
a.can_choose=a.my_iconlv>=a._data.open_level
a._index=c
a.img_sign:setVisible(false)
a:addItemIcon(a._data)
end
_B(_M,"addItemIcon",7479,"setSelected",2,"cancelSelected",2,"dispose",956) end)
_R("game/game_TM/modules_TM/legionCrossServer/setting/LegionCrossServerIconChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerIconChooseChooseCell=_RT"legionCrossServer.setting.LegionCrossServerIconChooseCell"
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
_BT(_M,"ctor",4730)
function init(a)
a.panel=g.baseJsonUI:new("UI_clan_cross_server_sign_tm")
a.listview=a.panel:getUIByName("ListView_icon")
a.bt=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,LegionCrossServerIconChooseChooseCell,150,20,4,180,0)
a._listViewAdapter:resetData(a._data)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=a.panel:getUIByName("Label_title")
b:setText(string.format("%s",lang("legion_modify_icon")))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
end
_B(_M,"createTabEvent",2612,"createTabSound",1933)
_BT(_M,"chooseItem",6615)
_B(_M,"dispose",1283)
_BT(_M,"getName",447) end)
_R("game/game_TM/modules_TM/legionCrossServer/setting/LegionCrossServerPasswordPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_proxy=nil
_type=nil
_B(_M,"dispose",1650)
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionCrossServerProxy:ins()
a._type=c.type
a.cost_num=c.cost_num
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_password_tm")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._panel:getUIByName("Label_title"):setText(lang("legion_password"))
a._panel:getUIByName("Label_des1"):setText(lang("legion_password_des1"))
a._panel:getUIByName("Label_des"):setText(lang("legoin_default_password_tip"))
a._panel:getUIByName("Label_password"):setText(string.format("%s:",lang("legion_password")))
a._btn_confirm=a._panel:getUIByName("Button_confirm")
a._btn_confirm:setTitleText(lang("ok"))
local b="FZY4JW--GB1-0.ttf"
local c=CCSize(300,50)
local d=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))
a._inputBox:setPosition(ccp(573,320))
a._inputBox:setFont(b,22)
a._inputBox:setPlaceHolder(lang("legion_input_password"))
a._inputBox:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setInputMode(kEditBoxInputModePhoneNumber)
a._inputBox:setReturnType(kKeyboardReturnTypeSend)
a._inputBox:setInputFlag(kEditBoxInputFlagPassword)
a._inputBox:setMaxLength(LegionCrossServerConst.LEGION_CROSS_SERVER_PASSWORD_LENGTH)
a._inputBox:setTouchPriority(-128)
a._panel:addNode(a._inputBox,2)
end
function sureHandler(a)
local b=a._inputBox:getText()
if b then
local c=a._proxy:checkPassword(b,true)
if c then
if LegionCrossServerConst.OP_RENAME==a._type then
a._proxy:sendRename(b,a.cost_num)
elseif LegionCrossServerConst.OP_DELETE_LEGION_CROSS_SERVER==a._type then
end
end
end
end
_B(_M,"createEventTable",2619)
_BT(_M,"getName",450) end)
_R("game/game_TM/modules_TM/legionCrossServer/setting/LegionCrossServerRenamePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_rename_tm")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_name")
b:setText(lang("legion_rename"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Label_24"):setText(string.format("%s:",lang("spend")))
local c=a._panel:getUIByName("Image_gold")
local d=a._panel:getUIByName("Label_glod")
local e=g.priceIconFactory_TM:getPriceIconPath(1)
c:loadTexture(e)
local f=a:getGoldNum()
d:setText(string.format("%d",f or 0))
a._btn_rename=a._panel:getUIByName("Button_rename")
a._btn_rename:setTitleText(lang("ok"))
a._btn_rename:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local h="FZY4JW--GB1-0.ttf"
local i=CCSize(272,50)
local j=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(i,CCScale9Sprite:create(j))
a._inputBox:setPosition(ccp(568,360))
a._inputBox:setFont(h,22)
a._inputBox:setPlaceHolder(lang("legion_input_name"))
a._inputBox:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setInputMode(kEditBoxInputModeSingleLine)
a._inputBox:setReturnType(kKeyboardReturnTypeSend)
a._inputBox:setTouchPriority(-128)
a._panel:addNode(a._inputBox,2)
end
_BT(_M,"getGoldNum",4179)
function sureHandler(a)
if g.mainData_TM.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a._inputBox:getText()
if b then
local c=a._proxy:checkCanSendRename(b)
if c then
local d=a:getGoldNum()
a._proxy:setNewLegionName(b)
g.moduleManager.open(g.panelNameConst_TM.legionCrossServerPasswordPanel,{type=LegionCrossServerConst.OP_RENAME,cost_num=d})
end
end
end
_B(_M,"createEventTable",2635,"createTabSound",1965)
_BT(_M,"getName",451) end)
_R("game/game_TM/modules_TM/legionCrossServer/setting/LegionCrossServerResetPasswordPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_password_set_tm")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_password"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
local c=a._panel:getUIByName("Label_old")
c:setText(string.format("%s:",lang("legion_old_password")))
local d=a._panel:getUIByName("Label_new")
d:setText(string.format("%s:",lang("legion_new_password")))
local e=a._panel:getUIByName("Label_new_again")
e:setText(string.format("%s:",lang("legion_new_password")))
a._panel:getUIByName("Label_des"):setText(lang("legoin_default_password_tip"))
a._btn_confirm=a._panel:getUIByName("Button_confirm")
a._btn_confirm:setTitleText(lang("ok"))
a._btn_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local f="FZY4JW--GB1-0.ttf"
local h=CCSize(250,50)
local i=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
local j=function(b)
if not b then
return
end
local c=ccp(b:getPosition())
c=b:getParent():convertToWorldSpace(c)
c=a._panel:convertToNodeSpace(c)
return c
end
local k=j(c)
local l=CCSize(250,50)
local m=10
k.x=k.x+c:getContentSize().width*0.5+m+l.width*0.5
a._input_old=a:getNewCreateEditBox()
a._input_old:setPosition(k)
a._input_old:setPlaceHolder(string.format("%s%s",lang("input"),lang("legion_old_password")))
a._panel:addNode(a._input_old,2)
k.y=j(d).y
a._input_new=a.getNewCreateEditBox()
a._input_new:setPlaceHolder(string.format("%s%s",lang("input"),lang("legion_new_password")))
a._input_new:setPosition(k)
a._panel:addNode(a._input_new,2)
k.y=j(e).y
a._input_again=a.getNewCreateEditBox()
a._input_again:setPlaceHolder(lang("legion_again_input_tip"))
a._input_again:setPosition(k)
a._panel:addNode(a._input_again,2)
end
_B(_M,"getNewCreateEditBox",7139,"sureHandler",5932,"createEventTable",2619,"createTabSound",1933)
_BT(_M,"getName",452) end)
_R("game/game_TM/modules_TM/legionCrossServer/setting/LegionCrossServerSettingPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_set_tm")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_title")
b:setText(string.format("%s%s",lang("legion"),lang("setting")))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a._btn_rename=a._panel:getUIByName("Button_rename")
a._btn_icon=a._panel:getUIByName("Button_clanIcon")
a._btn_password=a._panel:getUIByName("Button_password")
a._btn_qq=a._panel:getUIByName("Button_clanqq")
a._btn_rename:setTitleText(lang("legion_rename"))
a._btn_icon:setTitleText(lang("legion_modify_icon"))
a._btn_password:setTitleText(lang("legion_password"))
a._btn_qq:setTitleText(lang("legion_qq_qun"))
a._btn_icon:setVisible(true)
a._btn_rename:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_icon:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_password:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_qq:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
end
_BT(_M,"renameHandler",2819,"clanIconHandler",2818,"passwordHandler",2820,"qqHandler",2821)
_B(_M,"createEventTable",5897,"createTabSound",5113)
_BT(_M,"clickOutSideHandler",1292,"getName",453) end)
_R("game/game_TM/modules_TM/legionCrossServer/setting/LegionCrossServerSettingQQPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_clanQQ_set_tm")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_name")
b:setText(lang("legion_qq_qun"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
local c=a._panel:getUIByName("Label_24")
c:setText(lang("legion_set_qq")..":")
a._btn_set=a._panel:getUIByName("Button_rename")
a._btn_set:setTitleText(lang("ok"))
a._btn_set:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local d="FZY4JW--GB1-0.ttf"
local e=CCSize(272,50)
local f=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(e,CCScale9Sprite:create(f))
a._inputBox:setPosition(ccp(568,320))
a._inputBox:setFont(d,22)
a._inputBox:setPlaceHolder(lang("legion_input_qq"))
a._inputBox:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setInputMode(kEditBoxInputModePhoneNumber)
a._inputBox:setReturnType(kKeyboardReturnTypeSend)
a._inputBox:setMaxLength(LegionCrossServerConst.LEGION_CROSS_SERVER_QQ_LENGTH)
a._inputBox:setTouchPriority(-128)
a._panel:addNode(a._inputBox,2)
end
_B(_M,"setHandler",3926,"createEventTable",2634,"createTabSound",1965,"clickOutSideHandler",143)
_BT(_M,"getName",454) end)
