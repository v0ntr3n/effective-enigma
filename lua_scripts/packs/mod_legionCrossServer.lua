local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/legionCrossServer/CrossServerFriendInfoPanel",function(...) module(...,_SM"ranklist.components.RanklistFiendInfoPanel",_PS)
function run(a)
super.run(a)
local b=string.format(".s%s",a.friendData.server_id%10000)
a.Label_name:setText(string.format("%s%s",a.friendData.uname,b))
a.Label_guildName:setText(a.friendData["cross_guild_name"]or lang("friend_3"))
a.panel:getUIByName("Label_gongHui1"):setText(lang("translate_3591"))
a.panel:getUIByName("Label_gongHui1"):setPositionX(589-22)
end
_B(_M,"getName",391) end)
_R("game/modules/legionCrossServer/EnLegionCrossServerProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3)
function essentialData(a)
if g.mainData.legionCrossServerData:getGuildID()then
return{g.mainData.legionCrossServerMemberData,g.mainData.legionCrossServerCopyData,g.mainData.legionCrossServerBattleSignData,
g.mainData.legionCrossServerBattleFightData}
end
return{}
end
_B(_M,"enterLegion",4692,"enterLegionCopy",4271) end)
_A("game/modules/legionCrossServer/InputPanelCrossServer","game/modules/legion/InputPanel")
_R("game/modules/legionCrossServer/LegionCrossServerBasePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerHallUIAdapter=_RM"legionCrossServer.building.LegionCrossServerHallUIAdapter"
LegionCrossServerTrendsUIAdapter=_RM"legionCrossServer.building.LegionCrossServerTrendsUIAdapter"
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
a._panel=g.baseJsonUI:new("UI_clan_cross_server_info")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a:initTabButtons()
a:showCurAdapter()
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initTabButtons",7881,"setTabBtnInfo",5031,"showCurAdapter",5503,"tabBtnsHandler",2462,"createEventTable",2599,"createTabSound",1920,"getName",444) end)
_R("game/modules/legionCrossServer/LegionCrossServerBuildItem",function(...) module(...,_SU"BaseUI",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
DZJShader=require("game.battle.fight.shaders")
EnAwakeCopyProxy=_RM"awakeCopy.EnAwakeCopyProxy"
_proxy=nil
_build_id=nil
_con_size=nil
_is_valied=nil
_red_pos=nil
_B(_M,"dispose",3652,"ctor",3530,"initLayout",8142,"setBuildId",1228,"updateLayout",8217,"setRedState",5233,"setAnotherRedState",5234)
function buildHandler(a)
if LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID==a._build_id then
g.moduleManager.open(g.panelNameConst.legionCrossServerBasePanel)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SHOP_ID==a._build_id then
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID==a._build_id then
if not g.mainData.legionCrossServerData:getGuildID()then
return g.alertSuspend:showAlert(lang("translate_3578"))
end
if g.mainData.userdata.cross_guild_war_close then
return g.alertSuspend:showAlert(lang("openfunc_1"))
end
g.moduleManager.open(g.panelNameConst.superMapEnterSelectPanel)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITIAN_ID==a._build_id then
g.moduleManager.open(g.panelNameConst.legionCrossServerJiTianPanel)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID==a._build_id then
if not g.mainData.legionCrossServerData:getGuildID()then
return g.alertSuspend:showAlert(lang("translate_3578"))
end
if g.mainData.superMapCopyData:isOpen(true)then
g.moduleManager.open(g.sceneNameConst.superMapCopyScene,nil,true)
end
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_CANBAOGE_ID==a._build_id then
require("game.modules.robGrain.RobGrainProxy"):ins():enterRobGrain()
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_TOWER_ID==a._build_id then
local b=EnAwakeCopyProxy:ins()
b:enterAwakeCopy()
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID==a._build_id then
g.moduleManager.open(g.panelNameConst.hunshiAltarPanel)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT==a._build_id then
if not g.mainData.legionCrossFreightData:isFunctionOpen()then
return g.alertSuspend:showAlert("translate_2272")
end
g.moduleManager.open(g.sceneNameConst.legionCrossFreightScene,{["next"]="enter"},true)
end
end
_B(_M,"createEventTable",533,"createTabSound",533,"checkIDIsValid",102,"createInstance",239,"playRedEffect",4861,"playAnotherRedEffect",4862,"getRedMoveAction",6309) end)
_R("game/modules/legionCrossServer/LegionCrossServerCreatePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
_proxy=nil
_text=nil
_B(_M,"dispose",2511,"removeNoter",861,"addNoter",1455,"ctor",3050)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_found")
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
f:setTitleText(lang("legion_gold_build"))
f:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._need_gold=0
local h=g.databaseManager.clanCrossServerReader:getBuildCost()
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
local l=g.priceIconFactory:getPriceIconPath(i)
if l then
a._img_icon:loadTexture(l)
end
local m=a._panel:getUIByName("Label_glod")
m:setText(tostring(a._need_gold))
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"closeHandler",143)
function createResponse(a)
g.moduleManager.close(g.panelNameConst.legionCrossServerJoinPanel)
a:close()
local b=require("game.modules.legionCrossServer.EnLegionCrossServerProxy")
b:ins():enterLegion()
end
_B(_M,"createHandler",2740,"createEventTable",2622,"createTabSound",1942,"getName",446) end)
_R("game/modules/legionCrossServer/LegionCrossServerProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_member_info=nil
_cur_upgrade_build_id=nil
_new_legion_name=nil
_is_opened_notice=nil
itemChoose=nil
_B(_M,"ins",951,"ctor",1205,"_moduleRequestMethodName",313)
function essentialData(a)
local b=g.mainData.userdata.guildwar_close
local c=false
if not b then
end
if c then
return{g.mainData.legionCrossServerAdapterData,g.mainData.legionCrossServerData,g.mainData.shopClanData,
g.mainData.legionCrossServerCopyData,g.mainData.legionCrossServerMemberData,
g.mainData.legionCrossServerBattleSignData,g.mainData.legionCrossServerBattleFightData,
g.mainData.hunshiTechData
}
else
return{g.mainData.legionCrossServerAdapterData,g.mainData.legionCrossServerData,g.mainData.legionCrossServerMemberData,
g.mainData.hunshiTechData
}
end
end
_B(_M,"parseData",4720)
function getLegionChangeData(a)
local b=g.mainData.legionCrossServerData:getLegionIsChanged()
if b then
g.mainData.legionCrossServerCopyData:resetChapterData()
g.mainData.legionCrossServerCopyData:refreshLegionCopyBaseData()
end
g.mainData.legionCrossServerData:getLegionIsChanged(false)
end
_B(_M,"getInfoData",911,"getBuildInfoData",2033,"getMaxMember",3490,"getMemberInfo",2967,"getCurBuildId",47,"setNewLegionName",560,"getNewLegionName",64,"setIsOpenedNotice",559,"getIsOpenNotice",56,"checkCanCreateLegion",7962)
function signIn(a,b)
if not g.mainData.legionCrossServerData._member_info.can_sign then
g.alertSuspend:showAlert(lang("translate_3580"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_SIGN,
function(a,c)
if a=="ok"then
g.moduleManager.open(g.panelNameConst.legionCrossServerSignPopPanel)
local d=g.databaseManager.clanCrossServerReader:getRowById(1).sign_reward
g.rewardManager:addRewardByFixSingleData(d[1],false)
g.mainData.legionCrossServerData._member_info.can_sign=false
g.mainData.legionCrossServerData:updateSignRed()
if b then b()end
elseif a=="signed"then
g.alertSuspend:showAlert(lang("translate_3580"))
end
end)
end
function sendCreateLegion(a,b)
if not a:checkCanCreateLegion(b)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_CREATE,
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
g.mainData.legionCrossServerData:newGuild(e)
local f=g.databaseManager.clanCrossServerReader:getBuildCost()
g.spendManager:spendByFixTb(f)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CREATE)
g.mainData.hunshiTechData:setCalculateFlag()
FormationTipUtil:showFcTip()
g.bindableDataChecker:checkDataAvialable(function()end,{g.mainData.cleanBattleData})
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
local h=g.mainData.legionCrossServerData:getGuildJoinCD()
local i=g.timeManager:getServerTime()
local j=h-i
local k=math.ceil(j/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),k))
end
end
_B(_M,"updateLeader",1254)
function modifyPost(a,b)
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager.clanCrossServerPrivilegeReader:canEditPost(c)
if not d then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_MODIFYPOST,
function(a,b)
if"not_In_Guild"==a then
g.mainData.legionCrossServerData:quitLegion()
else
g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData.legionCrossServerData:modifyPost(b[1])
end
end,
{b})
return true
end
function modifySlogan(a,b)
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager.clanCrossServerPrivilegeReader:canEditSlogan(c)
if not d then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_MODIFYSLOGAN,
function(a,b)
if"not_In_Guild"==a then
g.mainData.legionCrossServerData:quitLegion()
else
g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData.legionCrossServerData:modifySlogan(b[1])
end
end,
{b})
return true
end
function memberInfo(a,b,c)
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
if b and c then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_MEMBERINFO,
function(a,b)
if"not_In_Guild"==a then
g.mainData.legionCrossServerData:quitLegion()
else
g.mainData.legionCrossServerData:onUpdateGuild(a)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_GET_MEMBER_INFO,a)
end
end,
{b,c})
end
end
function checkCanBuild(a,b)
if not b then
return
end
if not g.mainData.legionCrossServerData:getGuildID()then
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
local i=g.databaseManager.clanCrossServerReader:getAllBuildCost()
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
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_CONTRIBUTE,
function(c,d)
a:buildResponse(c,d,b)
end,
{b})
end
_B(_M,"buildResponse",4826,"checkCanGetProgressReward",7236)
function getProgressReward(a,b)
if not a:checkCanGetProgressReward(b)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_PROGRESS_REWARD,
function(b,c)
a:rewardResponse(b,c)
end,
{b})
end
_B(_M,"rewardResponse",6737,"getBuildData",7487,"getAllBuildIds",883)
function getBuildItemPosition(a,b)
local c={}
c[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID]=ccp(310,232)
c[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SHOP_ID]=ccp(75,319)
c[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID]=ccp(760,150)
c[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID]=ccp(5,45)
c[LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID]=ccp(630,385)
c[LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT]=ccp(430,-43)
return c[b]
end
_B(_M,"checkCanRename",6376,"checkCanSetPassword",6375,"checkCanChangeIcon",6374,"checkCanSetQQ",6377,"checkCanOpenSetPanel",5270)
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
local d=g.databaseManager.clanCrossServerReader:getRenameCost()
local e=g.spendManager:checkIsEnoughByFixTb(d,true)
if not e then
return
end
return true
end
function sendRename(a,b)
local c=a._new_legion_name
if not a:checkCanSendRename(c)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_MODIFY_NAME,
function(b,c)
a:onResponseRename(b,c)
end,
{c,b})
end
function onResponseRename(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
local d=c[1]
local e=b
local f=true
local h=false
if"ok"==e then
g.mainData.legionCrossServerData:setGuildName(d)
local i=g.databaseManager.clanCrossServerReader:getRenameCost()
g.spendManager:spendByFixTb(i)
g.alertSuspend:showAlert(lang("legion_rename_sucess_tip"))
a._new_legion_name=nil
h=true
elseif"input_length_over"==e then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
elseif"used"==e then
g.alertSuspend:showAlert(lang("legion_name_is_used"))
elseif"blank"==e then
g.alertSuspend:showAlert(lang("legion_name_has_blank"))
elseif"exceed"==e then
g.alertSuspend:showAlert(lang("legion_name_has_exceed"))
elseif"harmony"==e then
g.alertSuspend:showAlert(lang("legion_name_has_harmony"))
elseif"passWdError"==e then
f=false
g.alertSuspend:showAlert(string.format("%s%s",lang("legion_password"),lang("legion_password_error")))
end
if h then
g.moduleManager.close(g.panelNameConst.legionCrossServerRenamePanel)
end
if f then
g.moduleManager.close(g.panelNameConst.legionCrossServerPasswordPanel)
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
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_MODIFY_PASSWORD,
function(b,c)
a:onResponseResetPassword(b,e)
end,
{b,c})
end
end
_B(_M,"onResponseResetPassword",6410,"checkQQ",6793)
function sendSetQQ(a,b,c)
if not a:checkQQ(b,true)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_SET_QQ,
function(a,d)
if"not_In_Guild"==a then
g.mainData.legionCrossServerData:quitLegion()
elseif"ok"==a then
g.mainData.legionCrossServerData:modifyQQ(b)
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
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_SET_ICON,
function(a,c)
if"not_In_Guild"==a then
g.mainData.legionCrossServerData:quitLegion()
elseif"ok"==a then
g.mainData.legionCrossServerData:modifyGuildIcon(b)
end
end,
{b})
end end)
_R("game/modules/legionCrossServer/LegionCrossServerRedManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil _red_states=nil
_B(_M,"ins",951,"dispose",167)
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_TOWER_RED,a)
end
_B(_M,"ctor",960)
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_TOWER_RED,a.updateRedState,a)
end
function updateRedState(a,b)
local c=b.data
local d=c["key"]
local e=c["isShow"]
if not d then return end
a._red_states[d]=e
if e then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LEGION_CROSS_SERVER,isShow=e})
else
local f=false
for h,i in pairs(a._red_states)do
f=f or i
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LEGION_CROSS_SERVER,isShow=f})
end
end end)
_R("game/modules/legionCrossServer/LegionCrossServerScene",function(...) module(...,_SU"BaseScene",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerBuildItem=_RM"legionCrossServer.LegionCrossServerBuildItem"
ChatConst=_RC"ChatConst"
LegionCrossServerConst=_RC"LegionCrossServerConst"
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
a:removeNoter()
a:removeBindable()
a:removeTimer()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE,a)
removeNotification(g.shopConst.NOTE_SHOP_RED_POINT,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a)
removeNotification(g.noteConst.CHAT_MSG_CHANGE,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE,a.updateAllInfo,a)
regNotification(g.shopConst.NOTE_SHOP_RED_POINT,a.updateShopRed,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,a.updateJitianRed,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,a.updateLegionCopyRed,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a.updateMemberRed,a)
regNotification(g.noteConst.CHAT_MSG_CHANGE,a.updateChatRed,a)
end
_B(_M,"addBindable",7204,"removeBindable",6592)
function ctor(a,b)
super.ctor(a,b)
g.assetManager:addSpriteFrameByName("UI_clan")
g.assetManager:addSpriteFrameByName("clanBuilding")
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
a:updateShopRed()
a:updateJitianRed()
a:updateSignRed()
a:updateLegionCopyRed()
a:updateMemberRed()
a:updateFreightRed()
end
_B(_M,"sceneReady",6236)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_main")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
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
_B(_M,"updateLegionInfo",3043,"updateGuildName",2438,"onRecvSign",1648,"updateGuildLevel",7488,"updateGuildPost",3831,"updateGuildQQ",5097)
function updateGuildIcon(a)
local b=g.mainData.legionCrossServerData:getGuildIconId()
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
if e==LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID then
b=7
else
b=e
end
a._panel:addChild(f,b)
a._build_items[e]=f
end
end
end
_B(_M,"removeTimer",2567,"initTimer",3297,"onTimer",6497,"updateAllInfo",184)
function updateShopRed(a)
if not a._build_items then
return
end
local b=LegionCrossServerConst.LEGION_CROSS_SERVER_SHOP_ID
local c=a._build_items[b]
if c then
local d=g.mainData.shopClanCrossServerData:checkReward()
c:setRedState(d)
end
end
function updateJitianRed(a)
if not a._build_items then
return
end
local b=false
local c=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID
local d=a._build_items[c]
if d then
local e=g.mainData.legionCrossServerData:checkCanGetBuildBox()
d:setAnotherRedState(e)
if e then
b=false
else
local f=g.mainData.legionCrossServerData:checkHunshiAltarRp()
b=f
end
end
local h=g.mainData.hunshiTechData:getTechRedPoint()
d:setRedState(b or h)
end
_B(_M,"updateSignRed",2437,"updateLegionCopyRed",6821,"updateAwakeCopyRed",4989,"updateMemberRed",2440)
function updateLegionBattleTip(a)
local b=g.mainData.userdata.guildwar_close
local c=false
if not b then
local d=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_70)
if d then
c=true
end
end
end
function updateLegionBattleRed(a)
if not a._build_items then
return
end
local b=LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID
local c=a._build_items[b]
if c then
local d=g.mainData.superMapTaskData:getSuperMapTaskRpState()
c:setRedState(d)
end
end
_B(_M,"updateChatRed",3257,"updateGrainRed",4988)
function updateFreightRed(a)
if not a._build_items then
return
end
local b=LegionCrossServerConst.LEGION_CROSS_SERVER_FREIGHT
local c=a._build_items[b]
if c then
local d=g.mainData.legionCrossFreightData:checkQuickEntry()
c:setRedState(d)
if not d then
local e=g.mainData.legionCrossFreightData:checkWeekCardRed()
c:setAnotherRedState(e)
end
end
end
_B(_M,"memberHandler",1159)
function signHandler(a)
a._proxy:signIn(function()
a:updateSignRed()
a:updateJitianRed()
end)
end
function chatHandler(a)
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_GUILD_CROSS_SERVER})
a._img_chat_red:setVisible(false)
end
_B(_M,"otherLegionHandler",1158,"closeHandler",531,"battleHandler",1734)
function backScene(a)
super.backScene(a)
if g.mainData.legionCrossServerData:getGuildID()then
a:updateLegionCopyRed()
end
a:updateLegionBattleRed()
end
function createEventTable(a)
local b={}
b["Button_member"]=function()a:memberHandler()end
b["Button_chat"]=function()a:chatHandler()end
b["Button_other"]=function()a:otherLegionHandler()end
b["Button_back"]=function()a:closeHandler()end
b["Button_sign_in"]=function()a:signHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_member"]=g.soundConst.SOUND_MEMBER
b["Button_chat"]=g.soundConst.SOUND_CHAT
b["Button_other"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sign_in"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/legionCrossServer/building/LegionCrossServerAnnouncementPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
_proxy=nil
_B(_M,"dispose",1651,"removeBindable",1093,"ctor",3813,"addBindable",1714)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_announcement")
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
_B(_M,"updateGuildPost",3832,"updateGuildLeader",3830,"getName",442) end)
_R("game/modules/legionCrossServer/building/LegionCrossServerHallUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
ChatConst=_RC"ChatConst"
EditBox=_RU"EditBox"
_proxy=nil
_panel=nil
_post_type="post"
_slogan_type="slogan"
_cur_type=nil
_B(_M,"dispose",4903,"removeNoter",2370,"addNoter",3446,"addBindable",5925,"removeBindable",5149,"ctor",2395,"dataReady",1556)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_infoItem1")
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
_B(_M,"updateView",7700,"updateGuildName",2744,"updateGuildQQ",3995)
function updateGuildIcon(a)
local b=g.mainData.legionCrossServerData:getGuildIconId()
if b then
local c=g.databaseManager.clanIconReader:getIconPathById(b)
if c then
a._img_icon:loadTexture(c)
end
end
end
_B(_M,"updateBuildNum",6442,"updateLeader",6029,"updateInputBox",3875,"announceHandler",7533,"declarationHandler",7544,"settingHandler",5448,"createEventTable",5220,"createTabSound",4391) end)
_R("game/modules/legionCrossServer/building/LegionCrossServerSignPopPanel",function(...) module(...,_SM"legion.building.LegionBuildPopPanel",_PS)
_B(_M,"dispose",224)
function ctor(a,b,c)super.ctor(a)end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_build_pop")
a._panel:addEvent(a:createEventTab())
a:addWidget(a._panel)
a:setBlackBg()
a._lb_att1_name=a._panel:getUIByName("Label_add_name_1")
a._lb_att3_name=a._panel:getUIByName("Label_add_name_3")
a._lb_att1=a._panel:getUIByName("Label_add_1")
a._lb_att3=a._panel:getUIByName("Label_add_3")
a._lb_att3_name:setVisible(true)
a._lb_att3:setVisible(true)
end
function initHideLabel(a)
a._lb_att1_name:setVisible(false)
a._lb_att3_name:setVisible(false)
a._lb_att1:setVisible(false)
a._lb_att3:setVisible(false)
end
function updateValue(a)
local b=g.databaseManager.clanCrossServerReader:getRowById(1).sign_reward
a._lb_att3_name:setText(next(b)and g.priceIconFactory:getPriceNameByTypeAndID(b[1][1],b[1][2]))
local c=g.databaseManager.clanCrossServerReader:getRowById(1).sign_exp
a._lb_att1:setText(string.format(lang("translate_3593"),c))
a._lb_att3:setText("+"..(next(b)and b[1][3]))
end
function playPanelEffect(a)
local b=a._panel:getSize()
local c=0.1
a._panel:setVisible(true)
a._panel:setScale(0)
a._panel:setOpacity(0)
local d=CCArray:create()
d:addObject(CCScaleTo:create(c,1.2))
d:addObject(CCFadeIn:create(c))
local e=0.1
local f=CCArray:create()
f:addObject(CCSpawn:create(d))
f:addObject(CCScaleTo:create(e,1))
f:addObject(CCCallFunc:create(function()
local b=a._panel:getUIByName("Image_bg")
local c=ccp(b:getPosition())
c.y=c.y+b:getSize().height*0.5
UIEffectUtil:playArmature("zhandoushengliTX_hengfu_guang",nil,c,-1,a._panel)
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BUILD_SUCCESS)
a:playLabelEffect()
end))
a._panel:runAction(CCSequence:create(f))
end
function playLabelEffect(a)
a:playSignalLabelAction(a._lb_att1_name)
a:playSignalLabelAction(a._lb_att1,function()
a:playSignalLabelAction(a._lb_att3_name)
a:playSignalLabelAction(a._lb_att3,function()
a:setOutSideClose(true,true)
end)
end)
end
_B(_M,"getName",455) end)
_R("game/modules/legionCrossServer/building/LegionCrossServerTreadsCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
_label=nil
_index=nil
_size=nil
_data=nil
_B(_M,"dispose",3152)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_infoItem3")
a:addChild(a._panel)
a._size=a._panel:getSize()
a:setSize(a._size)
a:setTouchEnabled(false)
a._img_bg=a._panel:getUIByName("Image_bg")
end
_B(_M,"setData",3636,"updateCell",8418,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/legionCrossServer/building/LegionCrossServerTrendsProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _info_data=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_LEGION_CROSS_SERVER_GETDYNAMICLIST end
_B(_M,"essentialData",37)
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
a._info_data=b
end
_B(_M,"getInfoData",55) end)
_R("game/modules/legionCrossServer/building/LegionCrossServerTrendsUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
LegionCrossServerTrendsProxy=_RM"legionCrossServer.building.LegionCrossServerTrendsProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerTreadsCell=_RM"legionCrossServer.building.LegionCrossServerTreadsCell"
_proxy=nil
_B(_M,"dispose",3915,"ctor",4253)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_infoItem2")
a._listview=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,LegionCrossServerTreadsCell,50,5,1,865)
end
_B(_M,"dataReady",2137) end)
_R("game/modules/legionCrossServer/info/LegionCrossServerApplyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerMemberProxy=_RM"legionCrossServer.info.LegionCrossServerMemberProxy"
_panel=nil
_proxy=nil
_B(_M,"dispose",3150,"clearData",3977)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossServerMemberProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_cross_server_memberapply")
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
_B(_M,"setData",3762,"updateCell",6929,"setUserHead",7922,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",4981,"setSelected",2,"cancelSelected",2)
function acceptHandler(a)a._proxy:doAgreeApply(a._data)end
function refuseHandler(a)a._proxy:dorefuseApply(a._data)end
_B(_M,"createEventTable",4182,"createTabSound",3335) end)
_R("game/modules/legionCrossServer/info/LegionCrossServerAppointPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerMemberProxy=_RM"legionCrossServer.info.LegionCrossServerMemberProxy"
LegionCrossServerPositionCell=_RM"legionCrossServer.info.LegionCrossServerPositionCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_proxy=nil
_B(_M,"dispose",1652,"removeNoter",639,"addNoter",1199,"ctor",5251)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_appoint")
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
_B(_M,"appoint",4215,"getAppointNote",1515,"createEventTable",533,"closeHandler",143,"getName",443) end)
_R("game/modules/legionCrossServer/info/LegionCrossServerCheckMemberPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerMemberProxy=_RM"legionCrossServer.info.LegionCrossServerMemberProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
HeadIcon=_RU"headIcon.headIcon"
_proxy=nil
_data=nil
_B(_M,"dispose",976,"clearData",170,"ctor",4970)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_membeinfo")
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
local h=a._panel:getUIByName("Panel_vip_number")
a._lb_vip=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
h:addChild(a._lb_vip)
a._lb_vip:setAnchorPoint(ccp(0,0))
a._lb_vip:setPosition(ccp(0,-3))
a._lb_vip:setText(a._data.vip or 0)
local i=a._data["level"]or 0
a._lb_level=a._panel:getUIByName("Label_level")
a._lb_level:setText(tostring(i))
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
_B(_M,"setUserHead",7380,"removeUserHead",2231,"updateViewByInfo",36,"friendHandler",1798,"chatHandler",4435,"appointHandler",788,"checkFormationHandler",790,"fightHandler",791,"flowersHandler",2,"createEventTable",6424,"createTabSound",5612,"getName",445) end)
_R("game/modules/legionCrossServer/info/LegionCrossServerMemberCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerMemberProxy=_RM"legionCrossServer.info.LegionCrossServerMemberProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_panel=nil
_proxy=nil
_B(_M,"dispose",3786,"clearData",3977,"removeNoter",862)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossServerMemberProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_cross_server_member")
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
_B(_M,"addNoter",1456)
function getCostStrByContributeType(a,b)
local c=nil
if b then
local d=g.databaseManager.clanCrossServerReader:getBuildCostByType(b)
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
_B(_M,"setData",3638,"updateCell",8427,"setAllBtnNotEnabled",5918)
function setUserHead(a)
local b=a._data.pid
local c=a._data.server_id
local d=a._data.utid
if a and b and d then
a._note_head_icon=string.format("%s_%s_%s",
g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_ICON,b,d)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local e=a._data["quality"]
local f=a._data["dress_id"]
local h=g.userHeadManager:getUserHead(b,c,100,100,d,a._note_head_icon,e,f)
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
if g.mainData.cleanBattleData:isOpen()then
b=lang("translate_4100")
end
local c=function()a._proxy:doQuit(a._data)end
local d={
cancelCb=nil,
sureCb=c,
tip1=b,
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)
end
_B(_M,"removeHandler",6970,"createEventTable",5892,"createTabSound",5105) end)
_R("game/modules/legionCrossServer/info/LegionCrossServerMemberPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerMemberProxy=_RM"legionCrossServer.info.LegionCrossServerMemberProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerMemberCell=_RM"legionCrossServer.info.LegionCrossServerMemberCell"
LegionCrossServerApplyCell=_RM"legionCrossServer.info.LegionCrossServerApplyCell"
TabButtonList=_RU"TabButtonList"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_proxy=nil
_cur_type=nil
_member_type="member"
_apply_type="apply"
_member_list=nil
_apply_list=nil
_member_send_server=nil
_apply_send_server=nil
_B(_M,"dispose",6141,"removeNoter",6718)
function addNoter(a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETMEMBERLIST,a.updateList,a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETAPPLYLIST,a.updateList,a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_KICKMEMBER,a.removeMemberList,a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_AGREEAPPLY,a.agreeApplyList,a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_REFUSEAPPLY,a.refuseApplyList,a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,a.updateMemberType,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CLEAR_APPLY,a.clearApplyList,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_IMPEACH,a.updateImpeach,a)
end
_B(_M,"ctor",5631,"dataReady",2521)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_memberlist")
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
local b=g.databaseManager.clanCrossServerReader:getImpeachLimit()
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
_B(_M,"updateList",7683,"updateTypeLayer",7842,"updateImpeach",5747,"scrollingEvent",7423,"removeMemberList",4631,"agreeApplyList",5324,"refuseApplyList",4630,"clearApplyList",3872,"updateMemberType",6548,"updateRedState",2439,"memberHandler",2728,"applyHandler",4347,"refuseHandler",522,"createEventTable",2633,"createTabSound",1964,"getName",449) end)
_R("game/modules/legionCrossServer/info/LegionCrossServerMemberProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
FormationProxy=_RM"formation.FormationProxy"
network=require("system.Network")
_removeIndex=nil
_member_offSet=0
_apply_Offset=0
_all_member_num=nil
_cur_server_member_num=nil
_all_apply_num=nil
PGGE_REQUEST_NUM=g.databaseManager.clanCrossServerReader:getMaxClanMember()
_B(_M,"ins",951,"cotr",223,"_moduleRequestMethodName",315,"essentialData",680,"_moduleRequestArgs",516,"parseData",6691,"showReturnMessage",7855)
function newPageMember(a)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a._member_offSet<a._all_member_num then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_GETMEMBERLIST,
function(b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
a:newPageMemberParse(b)
end,
{a._member_offSet,PGGE_REQUEST_NUM})
end
end
_B(_M,"newPageMemberParse",5569)
function doApplyList(a)
if not g.mainData.legionCrossServerData:getGuildID()then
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
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_GETAPPLYLIST,
function(b,c)
a:applyListResponse(b,c)
end,
{a._apply_Offset,PGGE_REQUEST_NUM})
end
end
_B(_M,"applyListResponse",6352,"getMemberList",913,"getApplyList",912,"getRemoveIndex",67,"getMemberOffSet",62,"getApplyOffSet",42,"doCheck",2484)
function doImpeachment(a)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_IMPEACH,
function(b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
elseif"ok"==b then
g.mainData.legionCrossServerData:addImpeachNum(1)
g.alertSuspend:showAlert(lang("legion_impeachment_tips"))
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_IMPEACH)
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
if not g.mainData.legionCrossServerData:getGuildID()then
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
local b=g.mainData.legionCrossServerData:getGuildMemberType()
local c=g.netConst.CS_LEGION_CROSS_SERVER_QUIT
if LegionCrossServerConst.LEADER==b then
if a._all_member_num>1 then
g.alertSuspend:showAlert(lang("legion_leader_quit_tips"))
return
end
c=g.netConst.CS_LEGION_CROSS_SERVER_DISMISS
end
g.network:sendMsg(c,function(b,c)
a:quitResponse(b,c)
end)
end
function quitResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
elseif"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_quit_while_battle"))
return
elseif"warOn"==b then
g.alertSuspend:showAlert(lang("translate_3670"))
return
elseif"crazyWarOn"==b then
g.alertSuspend:showAlert(lang("translate_3903"))
return
elseif"inMonthWar"==b then
g.alertSuspend:showAlert(lang("translate_3671"))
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
elseif"fodder battle"==b then
g.alertSuspend:showAlert(lang("translate_4560"))
return
elseif"ok"==b then
local d=g.timeManager:getServerTime()
local e=g.databaseManager.clanCrossServerReader:getCD()
local f=d+tonumber(e)
g.mainData.legionCrossServerData:setGuildJoinCD(f)
g.mainData.legionCrossServerData:quitLegion()
g.mainData.hunshiTechData:setCalculateFlag()
else
a:showReturnMessage(b)
return
end
end
function doRemove(a,b,c)
if not g.mainData.legionCrossServerData:getGuildID()then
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
local d=g.databaseManager.clanCrossServerReader:getMaxRemoveMember()
local e=g.mainData.legionCrossServerData:getGuildRemoveNumber()
if e and e>=d then
g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_KICKMEMBER,
function(d)
a:doRemoveResponse(d,{b,c})
end,
{b,c})
end
function doRemoveResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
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
if"fodder battle"==b then
g.alertSuspend:showAlert(lang("translate_4561"))
return
end
if a:showReturnMessage(b)then
return
end
if"kick_num_limit"==b then
local d=g.databaseManager.clanCrossServerReader:getMaxRemoveMember()
g.mainData.legionCrossServerData:setGuildRemoveNumber(d)
g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return
end
if"ok"==b or"other_not_In_Guild"==b then
if"ok"==b then
g.mainData.legionCrossServerData:addGuildRemoveNumber(1)
end
local e=c[1]
local f=c[2]
a:handleRemoveMember(e,f)
end
end
_B(_M,"checkCanAgreeApply",6703)
function doAgreeApply(a,b)
if a:checkCanAgreeApply()then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_AGREEAPPLY,
function(c)
if"not_In_Guild"==c then
g.mainData.legionCrossServerData:quitLegion()
return
end
a:agreeApplyResponse(c,b)
end,
{b.qid})
end
end
_B(_M,"agreeApplyResponse",7986,"checkCanRefuseApply",6151)
function dorefuseApply(a,b)
if a:checkCanRefuseApply()and b then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_REFUSEAPPLY,
function(c)
a:refuseApplyResponse(c,b)
end,
{b.qid})
end
end
_B(_M,"refuseApplyResponse",6850)
function dorefuseAllApply(a)
if a:checkCanRefuseApply()then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_REFUSEALLAPPLY,
function(b,c)
a:refuseAllApplyResponse(b,c)
end,
{})
end
end
_B(_M,"refuseAllApplyResponse",6459,"getAppointPrivilege",7679,"addFriend",36,"appointPanel",5871)
function doFight(a,b,c,d)
require("game.modules.friend.FriendProxy"):ins():onTestAllPlatformPk(b.server_id,b.pid,b,function()
if c then c(d)end
end)
end
function doCheckFormation(a,b)
local c,d,e=b["server_id"],b["pid"],b["uid"]
g.network:sendMsg(g.netConst.CS_RANKLIST_FULL_FORMATION,function(a,b)
local c=HeroFormationInfo:new()
c:init(a)
FormationProxy:ins().heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)
end,{c,d,e})
end
_B(_M,"checkCanApoint",8212)
function resetLeader(a,b,c)
if b and c then
if not a:checkCanApoint(b,c)then
return
end
if c and c.server_id and c.pid then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_TRANSPRESIDENT,
function(b,d)
a:resetLeaderResponse(b,c)
end,
{c.server_id,c.pid})
end
end
end
_B(_M,"resetLeaderResponse",7481)
function appointMemberType(a,b,c)
if c and c.pid and c.server_id and b then
local d=c.pid
local e=c.server_id
if not a:checkCanApoint(b,c)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,
function(d,e)
a:appointResponse(d,c,b)
end,
{e,d,b})
end
end
_B(_M,"appointResponse",7995,"handleRemoveMember",5437,"checkIsBattleTime",1213,"checkIsCrossBattleTime",6) end)
_R("game/modules/legionCrossServer/info/LegionCrossServerPositionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_position")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._btn_position=a._panel:getUIByName("Button_position")
a._btn_position:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",3134,"updateCell",6251,"positionHandler",870,"createEventTable",2630,"createTabSound",1960) end)
_R("game/modules/legionCrossServer/join/LegionCrossServerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerJoinProxy=_RM"legionCrossServer.join.LegionCrossServerJoinProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_panel=nil
_is_max_num=nil
_B(_M,"dispose",1647)
function ctor(a)
super.ctor(a)
a._proxy=LegionCrossServerJoinProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_cross_server_preview")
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
if g.mainData.legionCrossServerData:getGuildID()then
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
if not g.mainData.legionCrossServerData:getGuildID()then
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
_B(_M,"setSelected",3810,"cancelSelected",3809,"applyHandler",4067,"applyCallBack",7058,"createEventTable",2595,"createTabSound",1917) end)
_R("game/modules/legionCrossServer/join/LegionCrossServerJoinPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerJoinProxy=_RM"legionCrossServer.join.LegionCrossServerJoinProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerCell=_RM"legionCrossServer.join.LegionCrossServerCell"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_proxy=nil
_list_send_server=nil
_search_send_server=nil
_type=nil
_list_type="list_type"
_search_type="search_type"
_B(_M,"dispose",6942,"removeNoter",2369,"addNoter",3445,"ctor",5307,"dataReady",6060)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_list")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._img_bg=a._panel:getUIByName("Image_7")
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
_B(_M,"updateLayout",8237,"scrollingEvent",7635,"resetList",2136,"resetSearchList",2138,"searchHandler",6596,"closeHandler",143,"foundHandler",1157,"createEventTable",4204,"createTabSound",3373,"getName",448) end)
_R("game/modules/legionCrossServer/join/LegionCrossServerJoinProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
_ins=nil
_all_list=nil
_search_list=nil
_list_Offset=0
_search_Offset=0
_all_list_num=0
_all_search_num=0
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",314,"_moduleRequestArgs",691,"essentialData",685,"parseData",5279,"listServeParse",5706)
function sendListServer(a)
if a._list_Offset<a._all_list_num then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_GETGUILDLIST,
function(b,c)
a:listServeParse(b)
end,
{a._list_Offset,LegionCrossServerConst.PGGE_REQUEST_NUM})
end
end
function doApply(a,b,c,d)
if g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_legion"))
return
end
local e=g.mainData.legionCrossServerData:getGuildJoinCD()
local f=g.timeManager:getServerTime()
if f>e then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_APPLY,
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
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_SEARCHGUILD,
function(b,c)
a:seachResponse(b,c)
end,
{0,LegionCrossServerConst.PGGE_REQUEST_NUM,b})
end
_B(_M,"seachResponse",5828)
function newPageSearch(a,b)
if a._search_Offset<a._all_search_num then
g.network:sendMsg(g.netConst.CS_LEGION_CROSS_SERVER_SEARCHGUILD,
function(b,c)
a:newPageSearchResponse(b,c)
end,
{a._search_Offset,LegionCrossServerConst.PGGE_REQUEST_NUM,b})
end
end
_B(_M,"newPageSearchResponse",5181,"getAllList",41,"getSearchList",70,"getListOffSet",59,"getSearchOffSet",69,"getIndexByGuildId",4892,"addDataToList",6088) end)
_R("game/modules/legionCrossServer/setting/LegionCrossServerIconChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
_isSelect=nil
_index=nil
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=LegionCrossServerProxy:ins()
a.panel=g.baseJsonUI:new("UI_clan_cross_server_sign_item")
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
a.my_iconid=g.mainData.legionCrossServerData:getGuildIconId()
a.my_iconlv=g.mainData.legionCrossServerData:getGuildLevel()
super.setData(a,b,c)
a._data=g.databaseManager.clanIconReader:getRowById(b)
a.can_choose=a.my_iconlv>=a._data.open_level
a._index=c
a.img_sign:setVisible(false)
a:addItemIcon(a._data)
end
_B(_M,"addItemIcon",7479,"setSelected",2,"cancelSelected",2,"dispose",956) end)
_R("game/modules/legionCrossServer/setting/LegionCrossServerIconChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCrossServerIconChooseChooseCell=_RM"legionCrossServer.setting.LegionCrossServerIconChooseCell"
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
_B(_M,"ctor",4730)
function init(a)
a.panel=g.baseJsonUI:new("UI_clan_cross_server_sign")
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
_B(_M,"createTabEvent",2612,"createTabSound",1933,"chooseItem",6615,"dispose",1283,"getName",447) end)
_R("game/modules/legionCrossServer/setting/LegionCrossServerPasswordPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_proxy=nil
_type=nil
_B(_M,"dispose",1650)
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionCrossServerProxy:ins()
a._type=c
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_password")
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
a._proxy:sendRename(b)
elseif LegionCrossServerConst.OP_DELETE_LEGION_CROSS_SERVER==a._type then
end
end
end
end
_B(_M,"createEventTable",2619,"getName",450) end)
_R("game/modules/legionCrossServer/setting/LegionCrossServerRenamePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_rename")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_name")
b:setText(lang("legion_rename"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Label_24"):setText(string.format("%s:",lang("spend")))
local c=a._panel:getUIByName("Image_gold")
local d=a._panel:getUIByName("Label_glod")
local e=g.databaseManager.clanCrossServerReader:getRenameCost()
local f=nil
local h=nil
for i,j in pairs(e)do
f=j[1]
h=j[2]
end
if f then
local k=g.priceIconFactory:getPriceIconPath(f)
c:loadTexture(k)
end
d:setText(string.format("%d",h or 0))
a._btn_rename=a._panel:getUIByName("Button_rename")
a._btn_rename:setTitleText(lang("ok"))
a._btn_rename:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local l="FZY4JW--GB1-0.ttf"
local m=CCSize(272,50)
local n=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(m,CCScale9Sprite:create(n))
a._inputBox:setPosition(ccp(568,360))
a._inputBox:setFont(l,22)
a._inputBox:setPlaceHolder(lang("legion_input_name"))
a._inputBox:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setInputMode(kEditBoxInputModeSingleLine)
a._inputBox:setReturnType(kKeyboardReturnTypeSend)
a._inputBox:setTouchPriority(-128)
a._panel:addNode(a._inputBox,2)
end
function sureHandler(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a._inputBox:getText()
if b then
local c=a._proxy:checkCanSendRename(b)
if c then
a._proxy:setNewLegionName(b)
g.moduleManager.open(g.panelNameConst.legionCrossServerPasswordPanel,LegionCrossServerConst.OP_RENAME)
end
end
end
_B(_M,"createEventTable",2635,"createTabSound",1965,"getName",451) end)
_R("game/modules/legionCrossServer/setting/LegionCrossServerResetPasswordPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_password_set")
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
_B(_M,"getNewCreateEditBox",7139,"sureHandler",5932,"createEventTable",2619,"createTabSound",1933,"getName",452) end)
_R("game/modules/legionCrossServer/setting/LegionCrossServerSettingPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_set")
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
_B(_M,"renameHandler",2819,"clanIconHandler",2818,"passwordHandler",2820,"qqHandler",2821,"createEventTable",5897,"createTabSound",5113,"clickOutSideHandler",1292,"getName",453) end)
_R("game/modules/legionCrossServer/setting/LegionCrossServerSettingQQPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCrossServerProxy=_RM"legionCrossServer.LegionCrossServerProxy"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_proxy=nil
_B(_M,"dispose",959,"ctor",3172)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_cross_server_clanQQ_set")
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
_B(_M,"setHandler",3926,"createEventTable",2634,"createTabSound",1965,"clickOutSideHandler",143,"getName",454) end)
