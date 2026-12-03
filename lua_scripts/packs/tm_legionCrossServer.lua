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
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_ins=nil
_member_info=nil
_cur_upgrade_build_id=nil
_new_legion_name=nil
_is_opened_notice=nil
itemChoose=nil
_B(_M,"ins",951,"ctor",1205)
_BT(_M,"_moduleRequestMethodName",313)
function essentialData(a)
local b=g.mainData_TM.userdata.guildwar_close
local c=false
if not b then
end
if c then
return{
g.mainData_TM.legionCrossServerAdapterData,
g.mainData_TM.legionCrossServerData,
g.mainData_TM.shopClanData,
g.mainData_TM.legionCrossServerCopyData,
g.mainData_TM.legionCrossServerMemberData,
g.mainData_TM.legionCrossServerBattleSignData,
g.mainData_TM.legionCrossServerBattleFightData,
g.mainData_TM.hunshiTechData,
}
else
return{
g.mainData_TM.legionCrossServerAdapterData,
g.mainData_TM.legionCrossServerData,
g.mainData_TM.legionCrossServerMemberData,
g.mainData_TM.legionCrossServerRenameData,
g.mainData_TM.cleanBattleBossData,
g.mainData_TM.hunshiTechData,
}
end
end
_BT(_M,"parseData",4720)
function getLegionChangeData(a)
local b=g.mainData_TM.legionCrossServerData:getLegionIsChanged()
g.mainData_TM.legionCrossServerData:getLegionIsChanged(false)
end
_BT(_M,"getInfoData",911,"getBuildInfoData",2033,"getMaxMember",3490,"getMemberInfo",2967)
_B(_M,"getCurBuildId",47,"setNewLegionName",560,"getNewLegionName",64,"setIsOpenedNotice",559,"getIsOpenNotice",56)
_BT(_M,"checkCanCreateLegion",7962)
function signIn(a,b)
if not g.mainData_TM.legionCrossServerData._member_info.can_sign then
g.alertSuspend:showAlert(lang("translate_3580"))
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SIGN,
function(a,c)
if a=="ok"then
g.moduleManager.open(g.panelNameConst_TM.legionCrossServerSignPopPanel)
local d=g.databaseManager_TM.clanCrossServerReader:getRowById(1).sign_reward
g.rewardManager_TM:addRewardByFixSingleData(d[1],false)
g.mainData_TM.legionCrossServerData._member_info.can_sign=false
g.mainData_TM.legionCrossServerData:updateSignRed()
if b then b()end
elseif a=="signed"then
g.alertSuspend:showAlert(lang("translate_3580"))
end
end)
end
function sendCreateLegion(a,b)
local c=g.databaseManager_TM.clanCrossServerReader:getBuildCost()
if not g.spendManager_TM:checkIsEnoughByFixTb(c,true)then
return
end
if not a:checkCanCreateLegion(b)then
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_CREATE,
function(b,c)
a:onResponseCreateLegion(b,c)
end,
{b})
end
function onResponseCreateLegion(a,b,c)
if not b then
g.alertSuspend:showAlert(lang("create_failed"))
return
end
local d=b.ret
if"ok"==d then
local e=b.info
g.mainData_TM.legionCrossServerAdapterData:resetState()
g.mainData_TM.legionCrossServerData:newGuild(e)
local f=g.databaseManager_TM.clanCrossServerReader:getBuildCost()
g.spendManager_TM:spendByFixTb(f)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_CREATE)
g.mainData_TM.hunshiTechData:setCalculateFlag()
FormationTipUtil:showFcTip()
elseif"input_length_over"==d then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
elseif"used"==d then
g.alertSuspend:showAlert(lang("legion_name_is_used"))
elseif"blank"==d then
g.alertSuspend:showAlert(lang("legion_name_has_blank"))
elseif"exceed"==d then
g.alertSuspend:showAlert(lang("legion_name_has_exceed"))
elseif"harmony"==d then
g.alertSuspend:showAlert(lang("legion_name_has_harmony"))
elseif"joincd"==d then
local h=g.mainData_TM.legionCrossServerData:getGuildJoinCD()
local i=g.timeManager:getServerTime()
local j=h-i
local k=math.ceil(j/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),k))
end
end
_BT(_M,"updateLeader",1254)
function modifyPost(a,b)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager_TM.clanCrossServerPrivilegeReader:canEditPost(c)
if not d then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFYPOST,
function(a,b)
if"not_In_Guild"==a then
g.mainData_TM.legionCrossServerData:quitLegion()
else
g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData_TM.legionCrossServerData:modifyPost(b[1])
end
end,
{b})
return true
end
function modifySlogan(a,b)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager_TM.clanCrossServerPrivilegeReader:canEditSlogan(c)
if not d then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFYSLOGAN,
function(a,b)
if"not_In_Guild"==a then
g.mainData_TM.legionCrossServerData:quitLegion()
else
g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData_TM.legionCrossServerData:modifySlogan(b[1])
end
end,
{b})
return true
end
function memberInfo(a,b,c)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
if b and c then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MEMBERINFO,
function(a,b)
if"not_In_Guild"==a then
g.mainData_TM.legionCrossServerData:quitLegion()
else
g.mainData_TM.legionCrossServerData:onUpdateGuild(a)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_GET_MEMBER_INFO,a)
end
end,
{b,c})
end
end
function checkCanBuild(a,b)
if not b then
return
end
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=a:getMemberInfo()
local d=nil
if c then
d=tonumber(c["contri_type"]or 0)
end
if d and d>0 then
g.alertSuspend:showAlert(lang("legion_has_build_tips"))
return
end
local e=a:getInfoData()
local f=e["contri_num"]
local h=e["member_limit"]
if f>=h+LegionCrossServerConst.UP_BUILD_LIMIT then
g.alertSuspend:showAlert(lang("translate_915"))
return
end
local i=g.databaseManager_TM.clanCrossServerReader:getAllBuildCost()
local j=i[b]
local k=tonumber(j[1]or 0)
local l=tonumber(j[2]or 0)
local m=g.spendManager:checkIsEnoughByInfo(k,l,true)
if not m then
return
end
return true
end
function build(a,b)
if not a:checkCanBuild(b)then
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_CONTRIBUTE,
function(c,d)
a:buildResponse(c,d,b)
end,
{b})
end
_BT(_M,"buildResponse",4826,"checkCanGetProgressReward",7236)
function getProgressReward(a,b)
if not a:checkCanGetProgressReward(b)then
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_PROGRESS_REWARD,
function(b,c)
a:rewardResponse(b,c)
end,
{b})
end
_BT(_M,"rewardResponse",6737,"getBuildData",7487,"getAllBuildIds",883)
function getBuildItemPosition(a,b)
local c=g.databaseManager_TM.clanCrossServerBuildReader:getClanBuildById(b)
if c and c["build_position"]then
return ccp(c["build_position"][1],c["build_position"][2])
end
end
_BT(_M,"checkCanRename",6376,"checkCanSetPassword",6375,"checkCanChangeIcon",6374,"checkCanSetQQ",6377)
_B(_M,"checkCanOpenSetPanel",5270)
function checkCanSendRename(a,b)
if not a:checkCanRename(true)then
return
end
local c=b
if not c or string.len(c)<=0 then
g.alertSuspend:showAlert(lang("legion_input_name"))
return
end
if c and g.stringUtil.utfStrLen(c)>LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
return
end
local d=a:getGoldNum()
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d,true)then
return
end
return true
end
_BT(_M,"getGoldNum",4179)
function sendRename(a,b,c)
local d=a._new_legion_name
if not a:checkCanSendRename(d)then
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFY_NAME,
function(b,d)
a:onResponseRename(b,d,c)
end,
{d,b})
end
function onResponseRename(a,b,c,d)
if"not_In_Guild"==b then
g.mainData_TM.legionCrossServerData:quitLegion()
return
end
local e=c[1]
local f=b
local h=true
local i=false
if"ok"==f then
g.mainData_TM.legionCrossServerData:setGuildName(e)
g.mainData_TM.userdata:delCopper(d)
g.mainData_TM.legionCrossServerData.clan_uname_change_num=g.mainData_TM.legionCrossServerData.clan_uname_change_num+1
g.alertSuspend:showAlert(lang("legion_rename_sucess_tip"))
a._new_legion_name=nil
i=true
elseif"input_length_over"==f then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
elseif"used"==f then
g.alertSuspend:showAlert(lang("legion_name_is_used"))
elseif"blank"==f then
g.alertSuspend:showAlert(lang("legion_name_has_blank"))
elseif"exceed"==f then
g.alertSuspend:showAlert(lang("legion_name_has_exceed"))
elseif"harmony"==f then
g.alertSuspend:showAlert(lang("legion_name_has_harmony"))
elseif"passWdError"==f then
h=false
g.alertSuspend:showAlert(string.format("%s%s",lang("legion_password"),lang("legion_password_error")))
end
if i then
g.moduleManager.close(g.panelNameConst_TM.legionCrossServerRenamePanel)
end
if h then
g.moduleManager.close(g.panelNameConst_TM.legionCrossServerPasswordPanel)
end
end
_B(_M,"checkPassword",7111)
function sendResetPassword(a,b,c,d,e)
if b and c and d then
if not a:checkPassword(b)then
g.alertSuspend:showAlert(string.format("%s%s",lang("legion_old_password"),lang("legion_password_error")))
return
end
if not a:checkPassword(c,true)or not a:checkPassword(d,true)then
return
end
if c~=d then
g.alertSuspend:showAlert(lang("legion_again_error"))
return
end
if b==c then
g.alertSuspend:showAlert(lang("legion_password_the_same_tip"))
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_MODIFY_PASSWORD,
function(b,c)
a:onResponseResetPassword(b,e)
end,
{b,c})
end
end
_BT(_M,"onResponseResetPassword",6410)
_B(_M,"checkQQ",6793)
function sendSetQQ(a,b,c)
if not a:checkQQ(b,true)then
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_QQ,
function(a,d)
if"not_In_Guild"==a then
g.mainData_TM.legionCrossServerData:quitLegion()
elseif"ok"==a then
g.mainData_TM.legionCrossServerData:modifyQQ(b)
if c then
c()
end
elseif"input_error"==a then
g.alertSuspend:showAlert(lang("legion_qq_input_error"))
end
end,
{b})
end
function sendChangeGuildIcon(a,b)
if not a:checkCanChangeIcon(true)then
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_ICON,
function(a,c)
if"not_In_Guild"==a then
g.mainData_TM.legionCrossServerData:quitLegion()
elseif"ok"==a then
g.mainData_TM.legionCrossServerData:modifyGuildIcon(b)
end
end,
{b})
end end)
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
_R("game/game_TM/modules_TM/legionCrossServer/LegionCrossServerScene",function(...) module(...,_SU"BaseScene",_PS)
LegionCrossServerProxy=_RT"legionCrossServer.LegionCrossServerProxy"
UIEffectUtil=_RU"UIEffectUtil"
LegionCrossServerBuildItem=_RT"legionCrossServer.LegionCrossServerBuildItem"
ChatConst=_RC"ChatConst"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
Image=_RU"Image"
_proxy=nil
_battle_proxy=nil
_show_build_id=nil
_build_items=nil
_timer=nil
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_clan_cross_server")
g.assetManager:removeSpriteFrameByName("clanBuilding")
a._proxy=nil
a._show_build_id=nil
a._build_items=nil
a:removeRes()
a:removeNoter()
a:removeBindable()
a:removeTimer()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE,a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a)
removeNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_RED,a)
removeNotification(g.noteConst_TM.CHAT_MSG_CHANGE,a)
removeNotification(g.superMapConst_TM.CC_NOTE_MAP_TASK_RP,a)
end
function addNoter(a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE,a.updateAllInfo,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,a.onUpdateBuildRp,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a.updateMemberRed,a)
regNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_RED,a.updateRenameRed,a)
regNotification(g.noteConst_TM.CHAT_MSG_CHANGE,a.updateChatRed,a)
regNotification(g.superMapConst_TM.CC_NOTE_MAP_TASK_RP,a.updateLegionBattleTip,a)
end
_BT(_M,"addBindable",7204,"removeBindable",6592)
function loadRes(a)g.assetManager:loadRes("common/UI_effcet_tongmingyouli")end
function removeRes(a)g.assetManager:removeRes("common/UI_effcet_tongmingyouli")end
function ctor(a,b)
super.ctor(a,b)
g.assetManager:addSpriteFrameByName("UI_clan")
g.assetManager:addSpriteFrameByName("clanBuilding")
a:loadRes()
a._proxy=LegionCrossServerProxy:ins()
a._proxy:getLegionChangeData()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:initBuildItems()
a:addNoter()
a:addBindable()
a:sceneReady()
a:updateSignRed()
a:updateRenameRed()
a:updateMemberRed()
a:updateBuildRp()
end
_BT(_M,"sceneReady",6236)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_main_tm")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._img_bg=a._panel:getUIByName("Image_bg")
g.selfAdaptationBgUtil.setLayoutScaleX(a._img_bg)
a._lb_legion_name=a._panel:getUIByName("Label_clanName")
local b=a._panel:getUIByName("Label_lv")
b:setText("LV.")
a._lb_level=a._panel:getUIByName("Label_level")
a._progress_level=a._panel:getUIByName("ProgressBar_buildValue")
a._lb_progress_level=a._panel:getUIByName("Label_buildValue")
local c=a._panel:getUIByName("Label_qq")
c:setText(string.format("%s:",lang("legion_qq_qun")))
a._lb_qq=a._panel:getUIByName("Label_qq_number")
a._lb_qq:setText(" ")
a._layer_top=a._panel:getUIByName("Panel_top")
a._layer_top:setZOrder(20)
a._layer_bottom=a._panel:getUIByName("Panel_bottom")
a._img_post_dialog=a._panel:getUIByName("Image_notice")
a._lb_notice=a._panel:getUIByName("Label_notice")
a._img_post_dialog:setVisible(false)
a._img_post_dialog:setZOrder(30)
a._lb_notice:setZOrder(31)
a._layer_bottom:setZOrder(32)
a._img_member_red=a._panel:getUIByName("Image_red")
a._img_member_red:setVisible(false)
a._btn_sign=a._panel:getUIByName("Button_sign_in")
a._label_sign=a._panel:getUIByName("Label_sign_in")
a._img_sign_red=a._panel:getUIByName("Image_SignInRed")
a._img_sign_red:setVisible(false)
a.Image_red_clanRename=a._panel:getUIByName("Image_red_clanRename")
a.Image_red_clanRename:setVisible(false)
a.Panel_clanRename_effect=a._panel:getUIByName("Panel_clanRename_effect")
a.effect_clanRename=a.effect_clanRename or UIEffectUtil:playArmature("UI_effcet_tongmingyouli",nil,ccp(0,0),1,a.Panel_clanRename_effect,0,nil,nil,1)
a.effect_clanRename:setScale(0.8)
if g.mainData_TM.legionCrossServerRenameData:isGainAll()then
a.effect_clanRename:setVisible(false)
else
a.effect_clanRename:setVisible(true)
end
a._img_chat_red=a._panel:getUIByName("Image_red_chat")
a._img_chat_red:setVisible(false)
a._img_legion_icon=a._panel:getUIByName("Image_clan_icon")
g.util.addLabelStroke(a._lb_legion_name)
g.util.addLabelStroke(b)
g.util.addLabelStroke(a._lb_level)
g.util.addLabelStroke(c)
g.util.addLabelStroke(a._lb_qq)
g.util.addLabelStroke(a._lb_progress_level)
g.util.addLabelStroke(a._label_sign,ccc3(255,248,208))
a:updateLegionInfo()
a:initTimer()
end
_B(_M,"updateLegionInfo",3043)
_BT(_M,"updateGuildName",2438)
_B(_M,"onRecvSign",1648)
_BT(_M,"updateGuildLevel",7488)
_B(_M,"updateGuildPost",3831,"updateGuildQQ",5097)
function updateGuildIcon(a)
local b=g.mainData_TM.legionCrossServerData:getGuildIconId()
if b then
local c=g.databaseManager.clanIconReader:getIconPathById(b)
if c then
a._img_legion_icon:setScale(0.8)
a._img_legion_icon:loadTexture(c)
end
end
end
function initBuildItems(a)
a._build_items={}
local b=1
local c=a._proxy:getAllBuildIds()
if c then
for d,e in pairs(c)do
local f=LegionCrossServerBuildItem:new()
f:setBuildId(e)
local h=a._proxy:getBuildItemPosition(e)
local i=CCEGLView:sharedOpenGLView():getDesignResolutionSize().height
if g.layerManager.selfAdaptation_scaleX>1.05 then
h.x=(h.x-370)*g.layerManager.selfAdaptation_scaleX+370
end
f:setPosition(h)
local j=20
if e==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID then
b=j
elseif e==LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT then
b=j
elseif e==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID then
b=j-1
elseif e==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID then
b=j-1
elseif e==LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID then
b=j-2
end
a._panel:addChild(f,b)
a._build_items[e]=f
end
end
end
_B(_M,"removeTimer",2567,"initTimer",3297,"onTimer",6497,"updateAllInfo",184,"updateShopRed",2)
function updateBuildRp(a)
if not a._build_items then
return
end
for b,c in pairs(a._build_items)do
local d=c
if d then
if b==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID then
local e=g.mainData_TM.legionCrossServerData:checkBossRp()
d:setRedState(e)
elseif b==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SIGN_ID then
a:updateSignRed()
elseif b==LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID then
a:updateLegionBattleTip()
elseif b==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID then
a:updateJitanRed()
end
end
end
end
function onUpdateBuildRp(a,b)
if not a._build_items then
return
end
local c=b.data.key
local d=a._build_items[c]
if d then
if c==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID then
local e=g.mainData_TM.legionCrossServerData:checkBossRp()
d:setRedState(e)
elseif c==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SIGN_ID then
a:updateSignRed()
elseif c==LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID then
a:updateLegionBattleTip()
elseif c==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID then
a:updateJitanRed()
end
end
end
function updateJitanRed(a)
if not a._build_items then
return
end
local b=false
local c=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID
local d=a._build_items[c]
local e=g.mainData_TM.hunshiTechData:getTechRedPoint()
d:setRedState(e)
end
function updateRenameRed(a)
local b=g.mainData_TM.legionCrossServerRenameData:getFuncRedPoint()
a.Image_red_clanRename:setVisible(b)
end
_BT(_M,"updateSignRed",2437,"updateLegionCopyRed",6821,"updateAwakeCopyRed",4989,"updateMemberRed",2440)
function updateLegionBattleTip(a)
local b=g.mainData_TM.userdata.guildwar_close
local c=false
if not b then
local d=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_1006)
if d then
c=true
end
end
if not a._build_items then
return
end
local e=LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID
local f=a._build_items[e]
if f then
local h=c and g.mainData_TM.superMapTaskData:getSuperMapTaskRpState()
f:setAnotherRedState(h)
f:setRedState(false)
end
end
_B(_M,"updateChatRed",3257)
_BT(_M,"updateGrainRed",4988)
function updateFreightRed(a)
if not a._build_items then
return
end
local b=LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT
local c=a._build_items[b]
if c then
local d=g.mainData_TM.legionCrossFreightData:checkQuickEntry()
c:setRedState(d)
end
end
_BT(_M,"memberHandler",1159)
function signHandler(a)
a._proxy:signIn(function()
a:updateSignRed()
end)
end
function onClickRename(a)
if not g.mainData_TM.legionCrossServerRenameData:isActOpen()then
g.alertSuspend:showAlert(lang("translate_4479"))
return
end
g.moduleManager.open(g.panelNameConst_TM.legionCrossServerRenameActPanel)
end
function chatHandler(a)
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_TIMEMACHINE})
a._img_chat_red:setVisible(false)
end
_BT(_M,"otherLegionHandler",1158)
_B(_M,"closeHandler",531)
_BT(_M,"battleHandler",1734)
function backScene(a)
super.backScene(a)
if g.mainData_TM.legionCrossServerData:getGuildID()then
end
a:updateLegionBattleTip()
end
function createEventTable(a)
local b={}
b["Button_member"]=function()a:memberHandler()end
b["Button_chat"]=function()a:chatHandler()end
b["Button_other"]=function()a:otherLegionHandler()end
b["Button_back"]=function()a:closeHandler()end
b["Button_sign_in"]=function()a:signHandler()end
b["Button_clanRename"]=function()a:onClickRename()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_member"]=g.soundConst.SOUND_MEMBER
b["Button_chat"]=g.soundConst.SOUND_CHAT
b["Button_other"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sign_in"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_clanRename"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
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
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerMemberCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerMemberProxy=_RT"legionCrossServer.info.LegionCrossServerMemberProxy"
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_panel=nil
_proxy=nil
_B(_M,"dispose",3786,"clearData",3977)
_BT(_M,"removeNoter",862)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossServerMemberProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_cross_server_member_tm")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
local b=a._panel:getUIByName("Label_10")
a._lb_contri_1=a._panel:getUIByName("Label_9")
a._lb_level=a._panel:getUIByName("Label_level")
a._lb_name=a._panel:getUIByName("Label_name")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
a._lb_ability=a._panel:getUIByName("Label_ability")
a._lb_line=a._panel:getUIByName("Label_leave")
a._lb_his_contri=a._panel:getUIByName("Label_contribution_add")
a._img_icon_bg=a._panel:getUIByName("Image_icon_bg")
a._btn_check=a._panel:getUIByName("Button_check")
a._btn_remove=a._panel:getUIByName("Button_remove")
a._btn_impeach=a._panel:getUIByName("Button_impeachment")
a._btn_quit=a._panel:getUIByName("Button_quit")
a._img_gold_icon=a._panel:getUIByName("Image_icon")
a._img_post_position=a._panel:getUIByName("Image_position")
a._btn_check:setTitleText(lang("PlunderNoticePanel_checkBtn"))
a._btn_remove:setTitleText(lang("legion_remove"))
a._btn_impeach:setTitleText(lang("legion_impeachment"))
a._btn_quit:setTitleText(lang("legion_quit"))
a._btn_check:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_remove:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_impeach:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_quit:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addNoter()
end
_BT(_M,"addNoter",1456)
function getCostStrByContributeType(a,b)
local c=nil
if b then
local d=g.databaseManager_TM.clanCrossServerReader:getBuildCostByType(b)
if d then
local e=d[1]
local f=d[2]
if e and f then
local h=g.util.dealNumToWanStr(f)
c=h..g.priceIconFactory:getPriceNameByTypeAndID(e)
end
end
end
return c
end
_B(_M,"setData",3638)
_BT(_M,"updateCell",8427)
_B(_M,"setAllBtnNotEnabled",5918)
function setUserHead(a)
local b=a._data.pid
local c=a._data.server_id
local d=a._data.utid
if a and b and d then
a._note_head_icon=string.format("%s_%s_%s",
g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_ICON,b,d)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local e=a._data["quality"]
local f=a._data["dress_id"]
local h=g.userHeadManager_TM:getUserHead(b,c,100,100,d,a._note_head_icon,e,f)
a:addUserHead(h)
local i=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,i,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(i,100)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",4981,"setSelected",2,"cancelSelected",2,"checkHandler",789,"impeachmentHandler",521)
function quitHandler(a)
local b=lang("legion_user_quit_legion")
local c=function()a._proxy:doQuit(a._data)end
local d={
cancelCb=nil,
sureCb=c,
tip1=b,
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,d)
end
_BT(_M,"removeHandler",6970)
_B(_M,"createEventTable",5892,"createTabSound",5105) end)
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
_R("game/game_TM/modules_TM/legionCrossServer/info/LegionCrossServerMemberProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
FormationProxy=_RT"formation.FormationProxy"
network=require("system.Network")
_removeIndex=nil
_member_offSet=0
_apply_Offset=0
_all_member_num=nil
_cur_server_member_num=nil
_all_apply_num=nil
PGGE_REQUEST_NUM=g.databaseManager_TM.clanCrossServerReader:getMaxClanMember()
_B(_M,"ins",951,"cotr",223)
_BT(_M,"_moduleRequestMethodName",315,"essentialData",680)
_B(_M,"_moduleRequestArgs",516)
_BT(_M,"parseData",6691)
_B(_M,"showReturnMessage",7855)
function newPageMember(a)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a._member_offSet<a._all_member_num then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETMEMBERLIST,
function(b,c)
if"not_In_Guild"==b then
g.mainData_TM.legionCrossServerData:quitLegion()
return
end
a:newPageMemberParse(b)
end,
{a._member_offSet,PGGE_REQUEST_NUM})
end
end
_BT(_M,"newPageMemberParse",5569)
function doApplyList(a)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
local b=false
if not a._all_apply_num then
b=true
elseif a._apply_Offset<a._all_apply_num then
b=true
end
if b then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_GETAPPLYLIST,
function(b,c)
a:applyListResponse(b,c)
end,
{a._apply_Offset,PGGE_REQUEST_NUM})
end
end
_BT(_M,"applyListResponse",6352,"getMemberList",913,"getApplyList",912)
_B(_M,"getRemoveIndex",67,"getMemberOffSet",62,"getApplyOffSet",42)
_BT(_M,"doCheck",2484)
function doImpeachment(a)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_IMPEACH,
function(b,c)
if"not_In_Guild"==b then
g.mainData_TM.legionCrossServerData:quitLegion()
elseif"ok"==b then
g.alertSuspend:showAlert(lang("legion_impeachment_tips"))
elseif"impeachSelf"==b then
g.alertSuspend:showAlert(lang("legion_cannot_impeach_self"))
elseif"haveImpeached"==b then
g.alertSuspend:showAlert(lang("legion_have_impeached"))
elseif"timeNotArrive"==b then
g.alertSuspend:showAlert(lang("legion_cannot_impeach"))
else
a:showReturnMessage(b)
end
end)
end
function doQuit(a)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a:checkIsBattleTime()then
g.alertSuspend:showAlert(lang("legion_cannot_quit_while_battle"))
return
end
if a:checkIsCrossBattleTime()then
g.alertSuspend:showAlert(lang("translate_1554"))
return
end
local b=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local c=g.netConst_TM.CS_LEGION_CROSS_SERVER_QUIT
if LegionCrossServerConst.LEADER==b then
if a._all_member_num>1 then
g.alertSuspend:showAlert(lang("legion_leader_quit_tips"))
return
end
c=g.netConst_TM.CS_LEGION_CROSS_SERVER_DISMISS
end
g.network:sendMsg(c,function(b,c)
a:quitResponse(b,c)
end)
end
function quitResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData_TM.legionCrossServerData:quitLegion()
return
elseif"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_quit_while_battle"))
return
elseif"warOn"==b then
g.alertSuspend:showAlert(lang("translate_4405"))
return
elseif"crazyWarOn"==b then
g.alertSuspend:showAlert(lang("translate_4406"))
return
elseif"inMonthWar"==b then
g.alertSuspend:showAlert(lang("translate_4407"))
return
elseif"inWeekWar"==b then
g.alertSuspend:showAlert(lang("translate_3672"))
return
elseif"inMonthCrazyWar"==b then
g.alertSuspend:showAlert(lang("translate_3904"))
return
elseif"inWeekCrazyWar"==b then
g.alertSuspend:showAlert(lang("translate_3672"))
return
elseif"inClanBattle"==b then
g.alertSuspend:showAlert(lang("translate_4042"))
return
elseif"bossMatched"==b then
g.alertSuspend:showAlert(lang("translate_4408"))
return
elseif"inWar"==b then
g.alertSuspend:showAlert(lang("translate_4409"))
return
elseif"ok"==b then
local d=g.timeManager:getServerTime()
local e=g.databaseManager_TM.clanCrossServerReader:getCD()
local f=d+tonumber(e)
g.mainData_TM.legionCrossServerData:setGuildJoinCD(f)
g.mainData_TM.legionCrossServerData:quitLegion()
else
a:showReturnMessage(b)
return
end
end
function doRemove(a,b,c)
if not g.mainData_TM.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a:checkIsBattleTime()then
g.alertSuspend:showAlert(lang("legion_cannot_remove_while_battle"))
return
end
if a:checkIsCrossBattleTime()then
g.alertSuspend:showAlert(lang("translate_1555"))
return
end
local d=g.databaseManager_TM.clanCrossServerReader:getMaxRemoveMember()
local e=g.mainData_TM.legionCrossServerData:getGuildRemoveNumber()
if e and e>=d then
g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_KICKMEMBER,
function(d)
a:doRemoveResponse(d,{b,c})
end,
{b,c})
end
function doRemoveResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData_TM.legionCrossServerData:quitLegion()
return
end
if"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_remove_while_battle"))
return
end
if"warOn"==b then
g.alertSuspend:showAlert(lang("translate_3673"))
return
end
if"crazyWarOn"==b then
g.alertSuspend:showAlert(lang("translate_3905"))
return
end
if a:showReturnMessage(b)then
return
end
if"kick_num_limit"==b then
local d=g.databaseManager_TM.clanCrossServerReader:getMaxRemoveMember()
g.mainData_TM.legionCrossServerData:setGuildRemoveNumber(d)
g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return
end
if"ok"==b or"other_not_In_Guild"==b then
if"ok"==b then
g.mainData_TM.legionCrossServerData:addGuildRemoveNumber(1)
end
local e=c[1]
local f=c[2]
a:handleRemoveMember(e,f)
end
end
_BT(_M,"checkCanAgreeApply",6703)
function doAgreeApply(a,b)
if a:checkCanAgreeApply()then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_AGREEAPPLY,
function(c)
if"not_In_Guild"==c then
g.mainData_TM.legionCrossServerData:quitLegion()
return
end
a:agreeApplyResponse(c,b)
end,
{b.qid})
end
end
_BT(_M,"agreeApplyResponse",7986,"checkCanRefuseApply",6151)
function dorefuseApply(a,b)
if a:checkCanRefuseApply()and b then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSEAPPLY,
function(c)
a:refuseApplyResponse(c,b)
end,
{b.qid})
end
end
_BT(_M,"refuseApplyResponse",6850)
function dorefuseAllApply(a)
if a:checkCanRefuseApply()then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSEALLAPPLY,
function(b,c)
a:refuseAllApplyResponse(b,c)
end,
{})
end
end
_BT(_M,"refuseAllApplyResponse",6459,"getAppointPrivilege",7679)
_B(_M,"addFriend",36)
_BT(_M,"appointPanel",5871)
function doFight(a,b,c,d)
require("game.game_TM.modules_TM.friend.FriendProxy"):ins():onTestAllPlatformPk(b.server_id,b.pid,b,function()
if c then c(d)end
end)
end
function doCheckFormation(a,b)
local c,d,e=b["server_id"],b["pid"],b["uid"]
g.network:sendMsg(g.netConst_TM.CS_RANKLIST_FULL_FORMATION,function(a,b)
local c=HeroFormationInfo:new()
c:init(a)
local d=FormationProxy:ins()
d.heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,{["ban_touch_all"]=true},true)
end,{c,d,e})
end
_BT(_M,"checkCanApoint",8212)
function resetLeader(a,b,c)
if b and c then
if not a:checkCanApoint(b,c)then
return
end
if c and c.server_id and c.pid then
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_TRANSPRESIDENT,
function(b,d)
a:resetLeaderResponse(b,c)
end,
{c.server_id,c.pid})
end
end
end
_BT(_M,"resetLeaderResponse",7481)
function appointMemberType(a,b,c)
if c and c.pid and c.server_id and b then
local d=c.pid
local e=c.server_id
if not a:checkCanApoint(b,c)then
return
end
g.network:sendMsg(g.netConst_TM.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,
function(d,e)
a:appointResponse(d,c,b)
end,
{e,d,b})
end
end
_BT(_M,"appointResponse",7995,"handleRemoveMember",5437,"checkIsBattleTime",1213)
_B(_M,"checkIsCrossBattleTime",6) end)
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
_B(_M,"ctor",4730)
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
