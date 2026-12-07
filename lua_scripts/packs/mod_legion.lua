local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/legion/EnLegionProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3)
function essentialData(a)
if g.mainData.legionData:getGuildID()then
return{g.mainData.legionMemberData,g.mainData.legionCopyData,g.mainData.legionBattleSignData,
g.mainData.legionBattleFightData}
end
return{}
end
_B(_M,"enterLegion",4693)
function enterLegionCopy(a)
if g.mainData.legionData:getGuildID()then
g.moduleManager.open(g.panelNameConst.legionCopyPanel)
else
g.alertSuspend:showAlert(lang("chat_27"))
end
end end)
_R("game/modules/legion/InputPanel",function(...) module(...,_SU"BasePanel",_PS)_data=nil _text=nil
function dispose(a)
a._data=nil
a._text=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._data=c or{}
a:setOutSideClose(true)
a:setContentSize(CCSize(g.config.fixSize.width,g.config.fixSize.height))
a:initLayout()
end
function initLayout(a)
local b=CCSize(640,60)
local c=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(b,CCScale9Sprite:create(c))
a._inputBox:setPosition(ccp(640,543))
a._inputBox:setFont("FZYHK--GBK1-0.ttf",22)
a._inputBox:setInputMode(kEditBoxInputModeSingleLine)
a._inputBox:setReturnType(kKeyboardReturnTypeDefault)
a._inputBox:setTouchPriority(-128)
a:addChild(a._inputBox,2)
local d=a._data["string"]or""
a._inputBox:setText(d)
local e=a._data["length"]
if e and e>0 then
a._inputBox:setMaxLength(e)
end
end
function clickOutSideHandler(a)
local b=a._inputBox:getText()
sendNotification(g.noteConst.NOTE_INPUT,b)
a:close()
end
function getName(a)return g.panelNameConst.inputPanel end end)
_R("game/modules/legion/LegionBasePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionConst=_RC"LegionConst"
LegionProxy=_RM"legion.LegionProxy"
LegionHallUIAdapter=_RM"legion.building.LegionHallUIAdapter"
LegionTrendsUIAdapter=_RM"legion.building.LegionTrendsUIAdapter"
TabButtonList=_RU"TabButtonList"
_proxy=nil
_panel=nil
_cur_build_id=nil
_cur_page=nil
_btn_list=nil
_cur_adapter=nil
page_info=LegionConst.LEGION_PAGE_INFO
page_treads=LegionConst.LEGION_PAGE_TRENDS
adapterMap=nil
pageMap=nil
_B(_M,"dispose",4901)
function ctor(a,b,c)
super.ctor(a)
a:initAdapter()
a._proxy=LegionProxy:ins()
if not c then
c={}
end
a._cur_build_id=c[1]or LegionConst.LEGION_BUILD_HALL_ID
a._cur_page=c[2]or pageMap[a._cur_build_id][1]
if LegionConst.LEGION_BUILD_HALL_ID==a._cur_build_id then
a._proxy:checkDataAvialable(function()a:initLayout()end)
else
a:initLayout()
end
a:setBlackBg()
end
function initAdapter(a)
pageMap={}
pageMap[LegionConst.LEGION_BUILD_HALL_ID]={}
pageMap[LegionConst.LEGION_BUILD_HALL_ID]={page_info,page_treads}
adapterMap={}
adapterMap[LegionConst.LEGION_BUILD_HALL_ID]={}
adapterMap[LegionConst.LEGION_BUILD_HALL_ID][page_info]=LegionHallUIAdapter
adapterMap[LegionConst.LEGION_BUILD_HALL_ID][page_treads]=LegionTrendsUIAdapter
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_info")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a:initTabButtons()
a:showCurAdapter()
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initTabButtons",7881)
function setTabBtnInfo(a)
if LegionConst.LEGION_BUILD_HALL_ID==a._cur_build_id then
local b=a._btn_list[1]
b:setTitleText(lang("legion_info"))
local c=a._btn_list[2]
c:setTitleText(lang("legion_trends"))
end
end
_B(_M,"showCurAdapter",5503,"tabBtnsHandler",2462,"createEventTable",2599,"createTabSound",1920)
function getName(a)return g.panelNameConst.legionBasePanel end end)
_R("game/modules/legion/LegionBuildItem",function(...) module(...,_SU"BaseUI",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
DZJShader=require("game.battle.fight.shaders")
EnAwakeCopyProxy=_RM"awakeCopy.EnAwakeCopyProxy"
_proxy=nil
_build_id=nil
_con_size=nil
_is_valied=nil
_red_pos=nil
_B(_M,"dispose",3652)
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=LegionProxy:ins()
a:initLayout()
end
_B(_M,"initLayout",8142,"setBuildId",1228)
function updateLayout(a)
if not a._build_id then
return
end
a._is_valied=a:checkIDIsValid(a._build_id)
local b=g.databaseManager.clanBuildReader:getClanBuildById(a._build_id)
local c=string.format("%s%s",g.resPathConst.GameImage,b["pic"])
if c then
a._btn_build:loadTextures(c,c,c)
end
a._btn_build:setPosition(ccp(a._con_size.width*0.5,a._con_size.height*0.5))
local d=b["title_path"]
if d then
local e=string.format("%s%s",g.resPathConst.GameImage,d)
a._img_title:loadTexture(e)
end
local f=b["pic_position"]
local h=ccp(f[1],f[2])
a._img_title:setPosition(h)
local i=b["tips_icon"]
if i then
local j=string.format("%s%s",g.resPathConst.GameImage,i)
a._img_red_icon:loadTexture(j)
end
local k=b["tips_icon2"]
if k then
local l=string.format("%s%s",g.resPathConst.GameImage,k)
a._img_red_icon2:loadTexture(l)
end
local m=b["tips_position"]
if m and m[1]then
a._red_pos=ccp(m[1],m[2])
a._img_red:setPosition(a._red_pos)
end
if not a._is_valied then
a._img_title:setVisible(false)
end
end
_B(_M,"setRedState",5233,"setAnotherRedState",5234)
function buildHandler(a)
if LegionConst.LEGION_BUILD_HALL_ID==a._build_id then
g.moduleManager.open(g.panelNameConst.legionBasePanel)
elseif LegionConst.LEGION_BUILD_SHOP_ID==a._build_id then
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_CLAN)
elseif LegionConst.LEGION_BUILD_JITIAN_ID==a._build_id then
g.moduleManager.open(g.panelNameConst.legionJiTianPanel)
elseif LegionConst.LEGION_BUILD_COPY_ID==a._build_id then
g.moduleManager.open(g.panelNameConst.legionCopyPanel)
elseif LegionConst.LEGION_BUILD_CANBAOGE_ID==a._build_id then
require("game.modules.robGrain.RobGrainProxy"):ins():enterRobGrain()
elseif LegionConst.LEGION_BUILD_TOWER_ID==a._build_id then
local b=EnAwakeCopyProxy:ins()
b:enterAwakeCopy()
end
end
_B(_M,"createEventTable",533,"createTabSound",533,"checkIDIsValid",102,"createInstance",239,"playRedEffect",4861,"playAnotherRedEffect",4862,"getRedMoveAction",6309) end)
_R("game/modules/legion/LegionCreatePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionConst=_RC"LegionConst"
LegionProxy=_RM"legion.LegionProxy"
_proxy=nil
_text=nil
_B(_M,"dispose",2511)
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_CREATE,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_CREATE,a.createResponse,a)end
_B(_M,"ctor",3051)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_found")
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
local h=g.databaseManager.clanReader:getBuildCost()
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
g.moduleManager.close(g.panelNameConst.legionJoinPanel)
a:close()
local b=require("game.modules.legion.EnLegionProxy")
b:ins():enterLegion()
end
_B(_M,"createHandler",2740,"createEventTable",2622,"createTabSound",1942)
function getName(a)return g.panelNameConst.legionCreatePanel end end)
_R("game/modules/legion/LegionProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionConst=_RC"LegionConst"
_ins=nil
_member_info=nil
_cur_upgrade_build_id=nil
_new_legion_name=nil
_is_opened_notice=nil
itemChoose=nil
_B(_M,"ins",951,"ctor",1205)
function _moduleRequestMethodName(a)return g.netConst.CS_LEGION_GETGUILDINFO end
function essentialData(a)
local b=g.mainData.userdata.guildwar_close
local c=false
if not b then
local d=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_70)
if d then
c=true
end
end
if c then
return{g.mainData.legionData,g.mainData.shopClanData,
g.mainData.legionCopyData,g.mainData.legionMemberData,
g.mainData.legionBattleSignData,g.mainData.legionBattleFightData}
else
return{g.mainData.legionData,g.mainData.shopClanData,
g.mainData.legionCopyData,g.mainData.legionMemberData}
end
end
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
else
a._member_info=nil
g.mainData.legionData:setInfoData(b)
sendNotification(g.noteConst.NOTE_LEGIION_INFO_UPDATE)
end
end
function getLegionChangeData(a)
local b=g.mainData.legionData:getLegionIsChanged()
if b then
g.mainData.legionCopyData:resetChapterData()
g.mainData.legionCopyData:refreshLegionCopyBaseData()
end
g.mainData.legionData:getLegionIsChanged(false)
end
function getInfoData(a)return g.mainData.legionData:getInfoData()end
function getBuildInfoData(a,b)
if b then
return g.mainData.legionData:getBuildInfoData(b)
end
end
function getMaxMember(a)
local b=g.mainData.legionData:getInfoData()
if b then
return tonumber(b["member_limit"]or 0)
end
return 0
end
function getMemberInfo(a)
if not a._member_info then
a._member_info=g.mainData.legionData:getMemberInfo()
end
return a._member_info
end
_B(_M,"getCurBuildId",47,"setNewLegionName",560,"getNewLegionName",64,"setIsOpenedNotice",559,"getIsOpenNotice",56)
function checkCanCreateLegion(a,b)
local c=g.mainData.legionData:getGuildID()
if c then
g.alertSuspend:showAlert(lang("legion_have_legion"))
return
end
local d=g.mainData.legionData:getGuildJoinCD()
local e=g.timeManager:getServerTime()
if e<d then
local f=d-e
local h=math.ceil(f/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),h))
return
end
local i=b
if not i or string.len(i)<=0 then
g.alertSuspend:showAlert(lang("legion_input_name"))
return
end
if i and g.stringUtil.utfStrLen(i)>LegionConst.LEGION_NAME_LENGTH then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionConst.LEGION_NAME_LENGTH))
return
end
local j=g.mainData.userdata:getCopper()
local k=g.databaseManager.clanReader:getBuildCost()
local l=g.spendManager:checkIsEnoughByFixTb(k,true)
if not l then
return
end
return true
end
function sendCreateLegion(a,b)
if not a:checkCanCreateLegion(b)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_CREATE,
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
g.mainData.legionData:newGuild(e)
local f=g.databaseManager.clanReader:getBuildCost()
g.spendManager:spendByFixTb(f)
sendNotification(g.noteConst.NOTE_LEGION_CREATE)
elseif"input_length_over"==d then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionConst.LEGION_NAME_LENGTH))
elseif"used"==d then
g.alertSuspend:showAlert(lang("legion_name_is_used"))
elseif"blank"==d then
g.alertSuspend:showAlert(lang("legion_name_has_blank"))
elseif"exceed"==d then
g.alertSuspend:showAlert(lang("legion_name_has_exceed"))
elseif"harmony"==d then
g.alertSuspend:showAlert(lang("legion_name_has_harmony"))
elseif"joincd"==d then
local h=g.mainData.legionData:getGuildJoinCD()
local i=g.timeManager:getServerTime()
local j=h-i
local k=math.ceil(j/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),k))
end
end
function updateLeader(a,b)g.mainData.legionData:updateLeader(b)end
function modifyPost(a,b)
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionData:getGuildMemberType()
local d=g.databaseManager.clanPrivilegeReader:canEditPost(c)
if not d then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_MODIFYPOST,
function(a,b)
if"not_In_Guild"==a then
g.mainData.legionData:quitLegion()
else
g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData.legionData:modifyPost(b[1])
end
end,
{b})
return true
end
function modifySlogan(a,b)
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionData:getGuildMemberType()
local d=g.databaseManager.clanPrivilegeReader:canEditSlogan(c)
if not d then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_MODIFYSLOGAN,
function(a,b)
if"not_In_Guild"==a then
g.mainData.legionData:quitLegion()
else
g.alertSuspend:showAlert(lang("legion_set_success"))
g.mainData.legionData:modifySlogan(b[1])
end
end,
{b})
return true
end
function memberInfo(a,b)
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
if b then
g.network:sendMsg(g.netConst.CS_LEGION_MEMBERINFO,
function(a,b)
if"not_In_Guild"==a then
g.mainData.legionData:quitLegion()
else
g.mainData.legionData:onUpdateGuild(a)
sendNotification(g.noteConst.NOTE_LEGION_GET_MEMBER_INFO,a)
end
end,
{b})
end
end
function checkCanBuild(a,b)
if not b then
return
end
if not g.mainData.legionData:getGuildID()then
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
if f>=h+LegionConst.UP_BUILD_LIMIT then
g.alertSuspend:showAlert(lang("translate_915"))
return
end
local i=g.databaseManager.clanReader:getAllBuildCost()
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
g.network:sendMsg(g.netConst.CS_LEGION_CONTRIBUTE,
function(c,d)
a:buildResponse(c,d,b)
end,
{b})
end
function buildResponse(a,b,c,d)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
g.mainData.legionData:onBuild(b,c)
sendNotification(g.noteConst.NOTE_LEGION_HALL_BUILD)
end
function checkCanGetProgressReward(a,b)
if not b then
return
end
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.databaseManager.clanReader:getAllSchedule()
local d=g.mainData.legionData:getGuildProgress()
local e=c[b]
local f=g.mainData.legionData:checkBuildBoxIsGeted(b)
if f then
g.alertSuspend:showAlert(lang("legion_get_progress_boxreward"))
return
elseif d>=e then
return true
else
g.alertSuspend:showAlert(lang("legion_less_progress"))
return
end
end
function getProgressReward(a,b)
if not a:checkCanGetProgressReward(b)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_PROGRESS_REWARD,
function(b,c)
a:rewardResponse(b,c)
end,
{b})
end
function rewardResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
local d=c[1]
g.mainData.legionData:onGetBoxReward(d)
local e=g.databaseManager.clanReader:getRewardBySchedule(d,g.mainData.userdata.level)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
sendNotification(g.noteConst.NOTE_LEGION_HALL_BOX_REWARD)
end
function getBuildData(a)
local b=g.databaseManager.clanReader:getAllBuildCost()
local c=g.databaseManager.clanReader:getGainAllBuild()
local d=g.databaseManager.clanReader:getAllGainContribute()
local e=g.databaseManager.clanReader:getAllGainSchedule()
local f={}
local h=0
h=#b
for i,j in ipairs(b)do
f[i]={}
f[i]["build_type"]=i
f[i]["build_cost"]=j
f[i]["build_num"]=c[i]
f[i]["build_contribute"]=d[i]
f[i]["build_schedule"]=e[i]
end
return f,h
end
function getAllBuildIds(a)return g.databaseManager.clanBuildReader:getAllIds()end
function getBuildItemPosition(a,b)
local c={}
c[LegionConst.LEGION_BUILD_HALL_ID]=ccp(340,212)
c[LegionConst.LEGION_BUILD_SHOP_ID]=ccp(79,319)
c[LegionConst.LEGION_BUILD_JITIAN_ID]=ccp(785,92)
c[LegionConst.LEGION_BUILD_COPY_ID]=ccp(29,40)
c[LegionConst.LEGION_BUILD_CANBAOGE_ID]=ccp(512,-45)
c[LegionConst.LEGION_BUILD_TOWER_ID]=ccp(627,364)
return c[b]
end
function checkCanRename(a,b)
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionData:getGuildMemberType()
local d=g.databaseManager.clanPrivilegeReader:canRename(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
function checkCanSetPassword(a,b)
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionData:getGuildMemberType()
local d=g.databaseManager.clanPrivilegeReader:canChangePassword(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
function checkCanChangeIcon(a,b)
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionData:getGuildMemberType()
local d=g.databaseManager.clanPrivilegeReader:canChangeIcon(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
function checkCanSetQQ(a,b)
if not g.mainData.legionData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionData:getGuildMemberType()
local d=g.databaseManager.clanPrivilegeReader:canSetQQ(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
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
if c and g.stringUtil.utfStrLen(c)>LegionConst.LEGION_NAME_LENGTH then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionConst.LEGION_NAME_LENGTH))
return
end
local d=g.databaseManager.clanReader:getRenameCost()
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
g.network:sendMsg(g.netConst.CS_LEGION_MODIFY_NAME,
function(b,c)
a:onResponseRename(b,c)
end,
{c,b})
end
function onResponseRename(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
local d=c[1]
local e=b
local f=true
local h=false
if"ok"==e then
g.mainData.legionData:setGuildName(d)
local i=g.databaseManager.clanReader:getRenameCost()
g.spendManager:spendByFixTb(i)
g.alertSuspend:showAlert(lang("legion_rename_sucess_tip"))
a._new_legion_name=nil
h=true
elseif"input_length_over"==e then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionConst.LEGION_NAME_LENGTH))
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
g.moduleManager.close(g.panelNameConst.legionRenamePanel)
end
if f then
g.moduleManager.close(g.panelNameConst.legionPasswordPanel)
end
end
function checkPassword(a,b,c)
local d=b
if not d or string.len(d)<=0 then
if c then
g.alertSuspend:showAlert(lang("legion_passwrod_input_empty"))
end
return
end
if string.len(d)~=LegionConst.LEGION_PASSWORD_LENGTH then
if c then
g.alertSuspend:showAlert(lang("legion_password_length_tip"))
end
return
end
if d=="000000"or(tonumber(d)and tonumber(d)>0)then
return true
else
if c then
g.alertSuspend:showAlert(lang("legion_password_length_tip"))
end
return
end
end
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
g.network:sendMsg(g.netConst.CS_LEGION_MODIFY_PASSWORD,
function(b,c)
a:onResponseResetPassword(b,e)
end,
{b,c})
end
end
function onResponseResetPassword(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
local d=b
if"ok"==d then
if c then
c()
end
g.alertSuspend:showAlert(lang("legion_sucess_set_password"))
elseif"passWdError"==b then
g.alertSuspend:showAlert(string.format("%s%s",lang("legion_old_password"),lang("legion_password_error")))
end
end
function checkQQ(a,b,c)
if not b or string.len(b)<=0 then
if c then
g.alertSuspend:showAlert(lang("legion_set_qq_empty"))
end
return
end
if string.len(b)>LegionConst.LEGION_QQ_LENGTH then
if c then
g.alertSuspend:showAlert(lang("legion_qq_pass_length"))
end
return
end
if tonumber(b)and tonumber(b)>0 then
return true
else
g.alertSuspend:showAlert(lang("legion_input_number"))
return
end
end
function sendSetQQ(a,b,c)
if not a:checkQQ(b,true)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_SET_QQ,
function(a,d)
if"not_In_Guild"==a then
g.mainData.legionData:quitLegion()
elseif"ok"==a then
g.mainData.legionData:modifyQQ(b)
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
g.network:sendMsg(g.netConst.CS_LEGION_SET_ICON,
function(a,c)
if"not_In_Guild"==a then
g.mainData.legionData:quitLegion()
elseif"ok"==a then
g.mainData.legionData:modifyGuildIcon(b)
end
end,
{b})
end end)
_R("game/modules/legion/LegionRedManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil _red_states=nil
_B(_M,"ins",951,"dispose",167)
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_BUILD_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_LEGION_COPY_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_MEMBER_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_TOWER_RED,a)
end
_B(_M,"ctor",960)
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_BUILD_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_LEGION_COPY_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_MEMBER_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_TOWER_RED,a.updateRedState,a)
end
function updateRedState(a,b)
local c=b.data
local d=c["key"]
local e=c["isShow"]
a._red_states[d]=e
if e then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_GONGHUI,isShow=e})
else
local f=false
for h,i in pairs(a._red_states)do
f=f or i
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_GONGHUI,isShow=f})
end
end end)
_R("game/modules/legion/LegionScene",function(...) module(...,_SU"BaseScene",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionBuildItem=_RM"legion.LegionBuildItem"
ChatConst=_RC"ChatConst"
LegionConst=_RC"LegionConst"
LegionBattleProxy=_RM"legionBattle.LegionBattleProxy"
Image=_RU"Image"
_proxy=nil
_battle_proxy=nil
_show_build_id=nil
_build_items=nil
_timer=nil
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_clan")
g.assetManager:removeSpriteFrameByName("clanBuilding")
a._battle_proxy:closeTimer()
a._battle_proxy=nil
a._proxy=nil
a._show_build_id=nil
a._build_items=nil
a:removeNoter()
a:removeBindable()
a:removeTimer()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGIION_INFO_UPDATE,a)
removeNotification(g.shopConst.NOTE_SHOP_RED_POINT,a)
removeNotification(g.noteConst.NOTE_LEGION_LEGION_COPY_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_MEMBER_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a)
removeNotification(g.noteConst.CHAT_MSG_CHANGE,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a)
removeNotification(g.noteConst.NOTE_LEGION_BUILD_RED,a)
removeNotification(g.noteConst.ROB_GRAIN_REFRESH_REDP,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGIION_INFO_UPDATE,a.updateAllInfo,a)
regNotification(g.shopConst.NOTE_SHOP_RED_POINT,a.updateShopRed,a)
regNotification(g.noteConst.NOTE_LEGION_LEGION_COPY_RED,a.updateLegionCopyRed,a)
regNotification(g.noteConst.NOTE_LEGION_MEMBER_RED,a.updateMemberRed,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS,a.updateLegionBattleTip,a)
regNotification(g.noteConst.CHAT_MSG_CHANGE,a.updateChatRed,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE,a.updateLegionBattleTip,a)
regNotification(g.noteConst.NOTE_LEGION_BUILD_RED,a.updateJitianRed,a)
regNotification(g.noteConst.ROB_GRAIN_REFRESH_REDP,a.updateGrainRed,a)
end
function addBindable(a)
g.mainData.legionData:bindSetter("_guild_level_change",a.updateGuildLevel,a)
g.mainData.legionData:bindSetter("_guild_post_change",a.updateGuildPost,a)
g.mainData.legionData:bindSetter("_guild_qq_change",a.updateGuildQQ,a)
g.mainData.legionData:bindSetter("_guild_name",a.updateGuildName,a)
g.mainData.legionData:bindSetter("_guild_build_change",a.updateGuildLevel,a)
g.mainData.legionData:bindSetter("_guild_icon_change",a.updateGuildIcon,a)
g.mainData.awakeCopyData:bindSetter("_attack_times_change",a.updateAwakeCopyRed,a)
end
function removeBindable(a)
g.mainData.legionData:unbindSetter("_guild_level_change",a)
g.mainData.legionData:unbindSetter("_guild_post_change",a)
g.mainData.legionData:unbindSetter("_guild_name",a)
g.mainData.legionData:unbindSetter("_guild_qq_change",a)
g.mainData.legionData:unbindSetter("_guild_build_change",a)
g.mainData.legionData:unbindSetter("_guild_icon_change",a)
g.mainData.awakeCopyData:unbindSetter("_attack_times_change",a)
end
function ctor(a,b)
super.ctor(a,b)
g.assetManager:addSpriteFrameByName("UI_clan")
g.assetManager:addSpriteFrameByName("clanBuilding")
a._battle_proxy=LegionBattleProxy:ins()
a._proxy=LegionProxy:ins()
a._proxy:getLegionChangeData()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a._battle_proxy:resetTimer()
g.mainData.legionBattleFightData:updateTimeState()
g.stat.sendStat(g.pointConst.POINT_LEGION)
a:initLayout()
a:initBuildItems()
a:addNoter()
a:addBindable()
a:sceneReady()
a:updateShopRed()
a:updateJitianRed()
a:updateLegionCopyRed()
a:updateAwakeCopyRed()
a:updateMemberRed()
a:updateGrainRed()
end
function sceneReady(a)
super.sceneReady(a)
local b=a._proxy:getIsOpenNotice()
if not b then
local c=a._proxy:getInfoData()
local d=c["post"]
if d and string.len(d)>0 then
g.moduleManager.open(g.panelNameConst.legionAnnouncementPanel)
a._proxy:setIsOpenedNotice(true)
end
end
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_main")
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
a._layer_bottom=a._panel:getUIByName("Panel_bottom")
a._img_post_dialog=a._panel:getUIByName("Image_notice")
a._lb_notice=a._panel:getUIByName("Label_notice")
a._img_post_dialog:setVisible(false)
a._img_member_red=a._panel:getUIByName("Image_red")
a._img_member_red:setVisible(false)
a._btn_battle=a._panel:getUIByName("Button_clanBattle")
a._img_battle_tip=a._panel:getUIByName("Image_clanBattle")
a._img_battle_red=a._panel:getUIByName("Image_clanBattleRed")
a._img_battle_red:setVisible(false)
a._img_chat_red=a._panel:getUIByName("Image_red_chat")
a._img_chat_red:setVisible(false)
a._img_legion_icon=a._panel:getUIByName("Image_clan_icon")
g.util.addLabelStroke(a._lb_legion_name)
g.util.addLabelStroke(b)
g.util.addLabelStroke(a._lb_level)
g.util.addLabelStroke(c)
g.util.addLabelStroke(a._lb_qq)
g.util.addLabelStroke(a._lb_progress_level)
a:updateLegionInfo()
a:initTimer()
end
_B(_M,"updateLegionInfo",3043)
function updateGuildName(a)
local b=g.mainData.legionData:getGuildName()
a._lb_legion_name:setText(b)
end
function updateGuildLevel(a)
local b=g.mainData.legionData:getGuildLevel()
a._lb_level:setText(tostring(b))
local c=g.databaseManager.clanBuildReader:getMaxLevel(LegionConst.LEGION_BUILD_HALL_ID)
local d=0
local e=""
if b>=c then
d=100
e="LV.MAX"
else
local f=a._proxy:getInfoData()
local h=f["curr_exp"]or""
local i=g.databaseManager.clanBuildReader:getUpScore(LegionConst.LEGION_BUILD_HALL_ID,b)or 0
d=h*100/i
e=string.format("%d/%d",h,i)
end
a._progress_level:setPercent(d)
a._lb_progress_level:setText(e)
a:updateLegionBattleTip()
end
_B(_M,"updateGuildPost",3831,"updateGuildQQ",5097)
function updateGuildIcon(a)
local b=g.mainData.legionData:getGuildIconId()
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
local f=LegionBuildItem:new()
f:setBuildId(e)
local g=a._proxy:getBuildItemPosition(e)
f:setPosition(g)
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
local b=LegionConst.LEGION_SHOP_ID
local c=a._build_items[b]
if c then
local d=g.mainData.shopClanData:checkReward()
c:setRedState(d)
end
end
function updateJitianRed(a)
if not a._build_items then
return
end
local b=LegionConst.LEGION_BUILD_JITIAN_ID
local c=a._build_items[b]
if c then
local d=g.mainData.legionData:checkCanGetBuildBox()
c:setAnotherRedState(d)
if d then
c:setRedState(false)
else
local e=g.mainData.legionData:checkCanBuildContri()
c:setRedState(e)
end
end
end
function updateLegionCopyRed(a)
if not a._build_items then
return
end
local b=LegionConst.LEGION_BUILD_COPY_ID
local c=a._build_items[b]
if c then
local d=g.mainData.legionCopyData:checkCanGetReward()
c:setRedState(d)
if d then
c:setAnotherRedState(false)
else
local e=g.mainData.legionCopyData:checkCanAttackCopy()
c:setAnotherRedState(e)
end
end
end
function updateAwakeCopyRed(a)
if not a._build_items then
return
end
local b=LegionConst.LEGION_BUILD_TOWER_ID
local c=a._build_items[b]
if c then
local d=g.mainData.awakeCopyData:checkOnlyHaveAttackTimes()
c:setRedState(d)
end
end
function updateMemberRed(a)
local b=g.mainData.legionMemberData:checkHasApply()
a._img_member_red:setVisible(b)
end
function updateLegionBattleTip(a)
local b=g.mainData.userdata.guildwar_close
local c=false
if not b then
local d=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_70)
if d then
c=true
end
end
a._btn_battle:setVisible(c)
if c then
local e=false
local f,h=a._battle_proxy:checkSignCondictions()
local i=nil
if f then
e=true
i=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_kebaoming")
end
local j=a._battle_proxy:checkIsAllBattleTime()
if j then
e=true
i=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_zhandouzhong")
end
a._img_battle_tip:setVisible(e)
if i then
a._img_battle_tip:loadTexture(i)
end
end
end
function updateLegionBattleRed(a)
local b=g.mainData.legionBattleFightData:checkCanGetReward()
a._img_battle_red:setVisible(b)
end
_B(_M,"updateChatRed",3257)
function updateGrainRed(a)
if not a._build_items then
return
end
local b=LegionConst.LEGION_BUILD_CANBAOGE_ID
local c=a._build_items[b]
if c then
local d=g.mainData.robGrainData:checkQuickEntry()
c:setRedState(d)
end
end
function memberHandler(a)g.moduleManager.open(g.panelNameConst.legionMemberPanel)end
_B(_M,"chatHandler",3444,"otherLegionHandler",1160,"closeHandler",531,"battleHandler",1733)
function backScene(a)
super.backScene(a)
if g.mainData.legionData:getGuildID()then
a:updateLegionCopyRed()
a:updateAwakeCopyRed()
a:updateLegionBattleTip()
g.mainData.legionBattleFightData:updateTimeState()
end
end
function createEventTable(a)
local b={}
b["Button_member"]=function()a:memberHandler()end
b["Button_chat"]=function()a:chatHandler()end
b["Button_other"]=function()a:otherLegionHandler()end
b["Button_back"]=function()a:closeHandler()end
b["Button_clanBattle"]=function()a:battleHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_member"]=g.soundConst.SOUND_MEMBER
b["Button_chat"]=g.soundConst.SOUND_CHAT
b["Button_other"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_clanBattle"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/legion/building/LegionAnnouncementPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionProxy=_RM"legion.LegionProxy"
_proxy=nil
_B(_M,"dispose",1651)
function removeBindable(a)g.mainData.legionData:unbindSetter("_guild_post_change",a)end
function ctor(a)
super.ctor(a)
a._proxy=LegionProxy:ins()
a:initLayout()
a:addBindable()
a:setOutSideClose(true)
end
function addBindable(a)
g.mainData.legionData:bindSetter("_guild_post_change",a.updateGuildPost,a)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_announcement")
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
function getName(a)return g.panelNameConst.legionAnnouncementPanel end end)
_R("game/modules/legion/building/LegionBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
_type=nil
function dispose(a)
a._proxy=nil
a._type=nil
if a._listViewWithBaseCellAdapter then
a._listViewWithBaseCellAdapter:dispose()
end
a._listViewWithBaseCellAdapter=nil
a:removeNoter()
super.dispose(a)
a:setOutSideClose(true)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_HALL_BOX_REWARD,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_HALL_BOX_REWARD,a.getRewardNoter,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionProxy:ins()
a._type=c
a:initLayout()
a:setOutSideClose(true)
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_box_reward"))
a._btn_reward=a._panel:getUIByName("Button_confirm")
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100)
local c=g.databaseManager.clanReader:getRewardBySchedule(a._type,g.mainData.userdata.level)
if#c>4 then
a._listViewWithBaseCellAdapter:resetData(c)
else
a:_setItemContainerData(c)
a._listViewWithBaseCellAdapter:resetData({})
end
local d=g.databaseManager.clanReader:getAllSchedule()
local e=d[a._type]
local f=g.mainData.legionData:getGuildProgress()
local h=a._panel:getUIByName("Label_information")
local i=a._panel:getUIByName("Label_num")
local j=a._panel:getUIByName("Label_information2")
h:setText(lang("legion_box_reward_tip1"))
i:setText(tostring(e))
j:setText(lang("can_get_reward"))
h:setAnchorPoint(ccp(1,0.5))
i:setAnchorPoint(ccp(0.5,0.5))
j:setAnchorPoint(ccp(0,0.5))
local k=g.mainData.legionData:checkBuildBoxIsGeted(a._type)
if k then
a._btn_reward:setTitleText(lang("have_get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
i:setColor(ccc3(0,255,0))
elseif f>=e then
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(true)
g.util:shader(a._btn_reward,0)
i:setColor(ccc3(0,255,0))
else
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
i:setColor(ccc3(255,0,0))
end
a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)
local l,m=i:getPosition()
local n=i:getContentSize()
h:setPosition(ccp(l-n.width*0.5,m))
j:setPosition(ccp(l+n.width*0.5,m))
end
_B(_M,"_initItemContainer",2289,"_setItemContainerData",7517)
function getRewardNoter(a,b)a:close()end
function getReward(a)a._proxy:getProgressReward(a._type)end
_B(_M,"createEventTab",2616,"createTabSound",1933)
function getName(a)return g.panelNameConst.legionBoxRewardPanel end end)
_R("game/modules/legion/building/LegionBuildCell",function(...) module(...,_SU"BaseListViewCell",_PS)LegionProxy=_RM"legion.LegionProxy"LegionConst=_RC"LegionConst"UIEffectUtil=require"ui.UIEffectUtil"_type=nil _data=nil _lst_contri_type=nil
function dispose(a)a._type=nil a._data=nil a._img_icon=nil a._proxy=nil a._less_tips=nil a._name_path=nil a._lst_contri_type=nil a:removeNoter()super.dispose(a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_HALL_BUILD,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_HALL_BUILD,a.updateContriType,a)end
_B(_M,"ctor",3051)
function initLayout(a)a._panel=g.baseJsonUI:new"UI_clan_build_item"a._panel:addEvent(a:createEventTable())a:setSize(a._panel:getSize())a:addChild(a._panel)a._name_path={"public_word_clan_chuji","public_word_clan_zhongji","public_word_clangaoji"}a._img_name=a._panel:getUIByName"Image_name"a._img_icon=a._panel:getUIByName"Image_icon"a._img_tag=a._panel:getUIByName"Image_7"local b=a._panel:getUIByName"Label_cost_name"b:setText(lang"legion_build")g.util.addLabelStroke(b,ccc3(0x5c,0x33,0x20))a._lb_cost=a._panel:getUIByName"Label_cost"g.util.addLabelStroke(a._lb_cost,ccc3(0x5c,0x33,0x20))a._panel:getUIByName"Label_add_name_1":setText(lang"legion_info_build")a._panel:getUIByName"Label_add_name_2":setText(lang"legion_person_contribute")a._panel:getUIByName"Label_add_name_3":setText(lang"legion_build_cur_progress")a._btn_build=a._panel:getUIByName"Button_build"a._lb_add_build_1=a._panel:getUIByName"Label_add_1"a._lb_add_build_2=a._panel:getUIByName"Label_add_2"a._lb_add_build_3=a._panel:getUIByName"Label_add_3"a._tag_paths={"public_icon_silverStack.png","public_icon_goldStack.png","public_icon_goldBag.png"}a._img_have_build=a._panel:getUIByName"Image_yijianshe"a._img_have_build:setVisible(false)a._panel:addTouchBeginSoundMap(a:createTabSound())end
function setData(a,b,c)super.setData(a,b,c)a._less_tips={}a._data=b a._type=a._data.build_type a:updateCell()end
function updateCell(a)a._contri_type=0 local b=a._proxy:getMemberInfo()if b then a._contri_type=tonumber(b.contri_type or 0)end local c=a._name_path[a._type]if c then local d=string.format("%s%s%s.png",g.resPathConst.PublicSource,"word/",c)a._img_name:loadTexture(d)end local e=a._data.build_cost local f=e[1]local h=e[2]local i=g.priceIconFactory:getPriceIconPath(f)a._img_icon:loadTexture(i)local j=a._tag_paths[a._type]if j then local k=g.resPathConst.PublicSourceIcon..j a._img_tag:loadTexture(k)end a._lb_cost:setText(tostring(h))local l=a._data.build_num local m=a._data.build_contribute[2]local n=a._data.build_schedule a._lb_add_build_1:setText("+"..l)a._lb_add_build_2:setText("+"..m)a._lb_add_build_3:setText("+"..n)local o=a._panel:getUIByName"Panel_3"local p,q=a._lb_cost:getPosition()local r=p+a._lb_cost:getContentSize().width o:setPosition(ccp(-r*.5,-15))local s=false if a._contri_type>0 then a._btn_build:setTouchEnabled(false)g.util:shader(a._btn_build,1,true)if a._type==a._contri_type then s=true end else a._btn_build:setTouchEnabled(true)g.util:shader(a._btn_build,0,true)end if s then if a._lst_contri_type and a._lst_contri_type~=a._contri_type then a:playBuildSucessEffect()else a._img_have_build:setVisible(true)end else a._img_have_build:setVisible(false)end a._lst_contri_type=a._contri_type end
function playBuildSucessEffect(a)local b={}local c=a._proxy:getBuildData()if c and c[a._type]then local d=c[a._type]local e=d.build_num local f=d.build_contribute[2]local h=d.build_schedule local i={lang"legion_info_build",lang"legion_person_contribute",lang"legion_build_cur_progress"}local j={string.format("+%d",e),string.format("+%d",f),string.format("+%d",h)}b.name=i b.att=j end a._img_have_build:setVisible(true)a._img_have_build:setScale(1)a._img_have_build:setOpacity(255)AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_IS_BUILD)g.moduleManager.open(g.panelNameConst.legionBuildPopPanel,b)end
function updateContriType(a)a:updateCell()end
function buildHandler(a)a._proxy:build(a._type)end
function createEventTable(a)local b={}b.Button_build=function()a:buildHandler()end return b end
function createTabSound(a)local b={}b.Button_build=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function setSelected(a)local b=a._proxy:getMemberInfo()if b then a._contri_type=tonumber(b.contri_type or 0)end if a._type==a._contri_type and a._contri_type>0 then g.util:shader(a._btn_build,1)a._btn_build:setTouchEnabled(false)end end
_B(_M,"cancelSelected",2) end)
_R("game/modules/legion/building/LegionBuildPopPanel",function(...) module(...,_SU"BasePanel",_PS)LegionProxy=_RM"legion.LegionProxy"LegionConst=_RC"LegionConst"UIEffectUtil=require"ui.UIEffectUtil"_info=nil
function dispose(a)a._proxy=nil a._info=nil a:removeRes()super.dispose(a)end
_B(_M,"removeRes",1086,"loadRes",1083)
function ctor(a,b,c)super.ctor(a)a:loadRes()a._proxy=LegionProxy:ins()a._info=c a:initLayout()a:initHideLabel()a:updateValue()a:playPanelEffect()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_clan_build_pop"a._panel:addEvent(a:createEventTab())a:addWidget(a._panel)a:setBlackBg()a._lb_att1_name=a._panel:getUIByName"Label_add_name_1"a._lb_att2_name=a._panel:getUIByName"Label_add_name_2"a._lb_att3_name=a._panel:getUIByName"Label_add_name_3"a._lb_att1=a._panel:getUIByName"Label_add_1"a._lb_att2=a._panel:getUIByName"Label_add_2"a._lb_att3=a._panel:getUIByName"Label_add_3"end
function initHideLabel(a)a._lb_att1_name:setVisible(true)a._lb_att2_name:setVisible(true)a._lb_att3_name:setVisible(true)a._lb_att1:setVisible(true)a._lb_att2:setVisible(true)a._lb_att3:setVisible(true)end
function updateValue(a)if a._info then local b=a._info.name or{}local c=a._info.att or{}a._lb_att1_name:setText(b[1]or"")a._lb_att2_name:setText(b[2]or"")a._lb_att3_name:setText(b[3]or"")a._lb_att1:setText(c[1]or"")a._lb_att2:setText(c[2]or"")a._lb_att3:setText(c[3]or"")end end
function playPanelEffect(a)a._panel:setVisible(true)a._panel:setScale(1)a._panel:setOpacity(255)local b=a._panel:getUIByName"Image_bg"local c=ccp(b:getPosition())c.y=c.y+b:getSize().height*.5 UIEffectUtil:playArmature("zhandoushengliTX_hengfu_guang",nil,c,-1,a._panel)AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BUILD_SUCCESS)a:playLabelEffect()end
function playLabelEffect(a)a._lb_att1_name:setVisible(true)a._lb_att2_name:setVisible(true)a._lb_att3_name:setVisible(true)a._lb_att1:setVisible(true)a._lb_att2:setVisible(true)a._lb_att3:setVisible(true)a:setOutSideClose(true,true)end
_B(_M,"playSignalLabelAction",7811,"createEventTab",533)
function getName(a)return g.panelNameConst.legionBuildPopPanel end end)
_R("game/modules/legion/building/LegionHallProgress",function(...) module(...,seeall("lib.Class"),_PS)
LegionHallProgressBox=_RM"legion.building.LegionHallProgressBox"
LegionProxy=_RM"legion.LegionProxy"
LegionHallProgressBox=_RM"legion.building.LegionHallProgressBox"
LegionConst=_RC"LegionConst"
_bar=nil
_barBg=nil
_boxContainer=nil
_data=nil
_box_items=nil
_max_progress=nil
_per_progress_data=nil
_proxy=nil
_per_distance=nil
function ctor(a)
super.ctor(a)
a._per_distance=nil
a._proxy=LegionProxy:ins()
end
function regProgressBar(a,b)a._bar=b end
_B(_M,"regProgressBarBg",547,"regBoxContainer",548)
function init(a)
a._data=g.databaseManager.clanReader:getAllSchedule()
local b=#a._data
local c=a._boxContainer:getSize().width
a._per_distance=c/(b+1)
local d=g.databaseManager.clanReader:getAllBuildCost()
local e=g.databaseManager.clanReader:getProgressByBuildType(#d)
local f=a._proxy:getMaxMember()
a._max_progress=e*f
a._per_progress_data={}
a._box_items={}
local h=(b+1)*a._per_distance
local i=a._boxContainer:getContentSize().width
if i<h then
local j=(b+1)*a._per_distance
a._boxContainer:setSize(CCSize(j,a._boxContainer:getSize().height))
a._barBg:setSize(CCSize(j,a._barBg:getSize().height))
a._bar:setSize(CCSize(j-40,a._bar:getSize().height))
local k=j*0.5
a._bar:setPositionX(k)
end
local l=a._per_distance
local m=5
for n,o in ipairs(a._data)do
local p=LegionHallProgressBox:new()
local q={}
q["type"]=n
q["progress"]=o
p:setData(q)
a._box_items[n]=p
local r=p:getContentSize()
p:setAnchorPoint(ccp(0.5,0))
p:setPosition(ccp(l,m))
a._boxContainer:addChild(p)
l=l+a._per_distance
end
a:updatePercent()
end
_B(_M,"updateProgress",3583)
function updatePercent(a)
a._cur_progress=g.mainData.legionData:getGuildProgress()
local b=a._boxContainer:getSize().width
local c=a._per_distance/b
local d=g.databaseManager.clanReader:getAllGainSchedule()
if a._cur_progress>0 then
local e=1
local f=0
while(a._data[e]and f<=0)do
local h=tonumber(a._data[e])
if a._cur_progress>h then
e=e+1
elseif a._cur_progress<=h then
local i=(e-1)*a._per_distance/b
local j=a._data[e-1]or 0
local k=(a._cur_progress-j)/(h-j)
f=i+c*k
end
end
local l=#a._data
if e>l then
local m=g.databaseManager.clanReader:getMaxClanMember()
local n=#d
local o=d[n]
local p=a._data[l]or 0
local q=m*o
local r=(a._cur_progress-p)/(q-p)
f=l*a._per_distance/b+c*r
end
if e>=l then
f=f+0.04
end
f=f*100
f=math.min(f,100)
a._bar:setPercent(f)
else
a._bar:setPercent(0)
end
end
function getWidth(a)return a._barBg:getSize().width end end)
_R("game/modules/legion/building/LegionHallProgressBox",function(...) module(...,_SU"BaseUI",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
UIEffectUtil=_RU"UIEffectUtil"
_normal_paths=nil
_reward_paths=nil
_opened_paths=nil
_data=nil
_proxy=nil
_have_geted=nil
function dispose(a)
a._normal_paths=nil
a._reward_paths=nil
a._opened_paths=nil
a._data=nil
a._proxy=nil
a:removeRes()
super.dispose(a)
end
_B(_M,"loadRes",618,"removeRes",627)
function ctor(a)
a._proxy=LegionProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_box")
a._panel:addEvent(a:_createEvents())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._rewardBtn=a._panel:getUIByName("Button_box")
a._rewardBtn:setScale(0.8)
a._scoreLbl=a._panel:getUIByName("Label_progress")
g.util.addLabelStroke(a._scoreLbl)
a._img_note=a._panel:getUIByName("Image_progress")
a._normal_paths={"public_box_1_close.png","public_box_2_close.png","public_box_3_close.png","public_box_4_close.png"}
a._reward_paths={"public_box_1_full.png","public_box_2_full.png","public_box_3_full.png","public_box_4_full.png"}
a._openen_paths={"public_box_1_open.png","public_box_2_open.png","public_box_3_open.png","public_box_4_open.png"}
a:loadRes()
end
function setData(a,b)a._data=b a:update()end
function update(a)
a._cur_progress=g.mainData.legionData:getGuildProgress()
a._type=a._data["type"]
a._progress=a._data["progress"]
a._scoreLbl:setText(tostring(a._progress))
local b=g.resPathConst.PublicSourceBox
a._have_geted=g.mainData.legionData:checkBuildBoxIsGeted(a._type)
local c=true
if a._have_geted then
local d=a._openen_paths[a._type]or a._openen_paths[1]
d=b..d
a._rewardBtn:loadTextureNormal(d)
else
if a._cur_progress<a._progress then
local e=a._normal_paths[a._type]or a._normal_paths[1]
e=b..e
a._rewardBtn:loadTextureNormal(e)
else
c=nil
local f=a._reward_paths[a._type]or a._reward_paths[1]
f=b..f
a._rewardBtn:loadTextureNormal(f)
if not a._box_armature then
a._box_armature=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a._rewardBtn)
end
end
end
if c then
if a._box_armature then
a._box_armature:removeFromParentAndCleanup(true)
a._box_armature=nil
end
end
end
function boxHandler(a)g.moduleManager.open(g.panelNameConst.legionBoxRewardPanel,a._type)end
_B(_M,"_createEvents",2603,"createTabSound",1922,"createInstance",239) end)
_R("game/modules/legion/building/LegionHallUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
ChatConst=_RC"ChatConst"
EditBox=_RU"EditBox"
_proxy=nil
_panel=nil
_post_type="post"
_slogan_type="slogan"
_cur_type=nil
_B(_M,"dispose",4903)
function removeNoter(a)
removeNotification(g.netConst.CS_LEGION_TRANSPRESIDENT,a)
removeNotification(g.noteConst.NOTE_LEGION_CLOSE_SETTING,a)
end
function addNoter(a)
regNotification(g.netConst.CS_LEGION_TRANSPRESIDENT,a.updateLeader,a)
regNotification(g.noteConst.NOTE_LEGION_CLOSE_SETTING,a.updateInputBox,a)
end
function addBindable(a)
g.mainData.legionData:bindSetter("_guild_build_change",a.updateBuildNum,a)
g.mainData.legionData:bindSetter("_guild_name",a.updateGuildName,a)
g.mainData.legionData:bindSetter("_guild_qq_change",a.updateGuildQQ,a)
g.mainData.legionData:bindSetter("_guild_icon_change",a.updateGuildIcon,a)
end
function removeBindable(a)
g.mainData.legionData:unbindSetter("_guild_build_change",a)
g.mainData.legionData:unbindSetter("_guild_name",a)
g.mainData.legionData:unbindSetter("_guild_qq_change",a)
g.mainData.legionData:unbindSetter("_guild_icon_change",a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionProxy:ins()
a:dataReady()
end
_B(_M,"dataReady",1556)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_infoItem1")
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
a._input_post:setMaxLength(LegionConst.LEGION_POST_LENGTH)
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
a._input_slogan:setMaxLength(LegionConst.LEGION_SLOGAN_LENGTH)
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
function updateView(a)
a._info_data=a._proxy:getInfoData()
if not a._info_data then
return
end
local b=g.mainData.legionData:getGuildLevel()
a._lb_level:setText(tostring(b))
local c=a._info_data["member_num"]
a._lb_member:setText(c.."/")
local d=a._info_data["member_limit"]or 0
a._lb_limit:setText(tostring(d))
local e=a._info_data["leader_name"]or""
a._lb_guild_leader:setText(e)
local f=a._info_data["post"]or" "
local h=a._info_data["slogan"]or" "
a._input_post:setText(f)
a._input_slogan:setText(h)
a:updateGuildName()
a:updateGuildQQ()
a:updateBuildNum()
a:updateGuildIcon()
end
function updateGuildName(a)
local b=g.mainData.legionData:getGuildName()or" "
a._lb_guild_name:setText(b)
end
_B(_M,"updateGuildQQ",3995)
function updateGuildIcon(a)
local b=g.mainData.legionData:getGuildIconId()
if b then
local c=g.databaseManager.clanIconReader:getIconPathById(b)
if c then
a._img_icon:loadTexture(c)
end
end
end
function updateBuildNum(a)
local b=g.mainData.legionData:getGuildLevel()
local c=string.format("LV.%d",b)
a._lb_level:setText(c)
local d=a._info_data["curr_exp"]or""
local e=g.databaseManager.clanBuildReader:getUpScore(LegionConst.LEGION_BUILD_HALL_ID,b)or 0
a._lb_build:setText(string.format("%d/%d",d,e))
end
_B(_M,"updateLeader",6029,"updateInputBox",3875,"announceHandler",7533,"declarationHandler",7544)
function settingHandler(a)
if a._proxy:checkCanOpenSetPanel()then
a._input_post:setVisible(false)
a._input_post:setEnabled(false)
a._input_slogan:setEnabled(false)
a._input_slogan:setVisible(false)
g.moduleManager.open(g.panelNameConst.legionSettingPanel)
end
end
_B(_M,"createEventTable",5220,"createTabSound",4391) end)
_R("game/modules/legion/building/LegionJiTianPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionBuildCell=_RM"legion.building.LegionBuildCell"
LegionHallProgress=_RM"legion.building.LegionHallProgress"
_contri_type=nil
_cur_progress=nil
_build_data=nil
_build_progress_layer=nil
_build_info=nil
function dispose(a)
a._proxy=nil
a._cur_progress=nil
a._contri_type=nil
a._build_progress_layer=nil
a._build_info=nil
if a._build_adapter then
a._build_adapter:dispose()
end
a._build_adapter=nil
a:removeNoter()
a:removeRes()
a:removeBindable()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_HALL_BUILD,a)
removeNotification(g.noteConst.NOTE_LEGION_HALL_BOX_REWARD,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_HALL_BUILD,a.updateView,a)
regNotification(g.noteConst.NOTE_LEGION_HALL_BOX_REWARD,a.updateBox,a)
end
function addBindable(a)
g.mainData.legionData:bindSetter("_guild_progress_change",a.updateView,a)
end
function removeBindable(a)g.mainData.legionData:unbindSetter("_guild_progress_change",a)end
function removeRes(a)
g.assetManager:removeRes("legion/juntuanjianhseTX_lizixing")
g.assetManager:removeRes("legion/juntuanjianhseTX_yijianshe")
end
function loadRes(a)
g.assetManager:loadRes("legion/juntuanjianhseTX_lizixing")
g.assetManager:loadRes("legion/juntuanjianhseTX_yijianshe")
end
function ctor(a)
super.ctor(a)
a._proxy=LegionProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:loadRes()
a:initLayout()
a:setBlackBg()
a:addNoter()
a:addBindable()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_hall")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_13")
b:setText(lang("legion_cur_progress")..":")
local c=a._panel:getUIByName("Label_14")
c:setText(lang("legion_build_number")..":")
a._lb_cur_progress=a._panel:getUIByName("Label_all_progress")
a._lb_build_number=a._panel:getUIByName("Label_people_num")
local d,e=a._proxy:getBuildData()
a._build_data=d
a:updateView()
a:initListView()
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
function initListView(a)
a._build_adapter=ListViewWithBaseCellAdapter:new()
a._listview=a._panel:getUIByName("ListView_14")
a._build_adapter:setBoundariesGap(0,0,20,0)
a._build_adapter:regUI(a._listview,LegionBuildCell,220,40,1,320,0)
a._build_adapter:resetData(a._build_data)
end
function updateView(a)a:updateHallInfo()a:updateBox()end
function updateMemberInfo(a)a:updateHallInfo()a:updateBox()end
function updateHallInfo(a)
a._cur_progress=g.mainData.legionData:getGuildProgress()
a._lb_cur_progress:setText(tostring(a._cur_progress))
local b=a._proxy:getInfoData()
local c=b["contri_num"]
local d=b["member_num"]
a._lb_build_number:setText(string.format("%d/%d",c,d))
end
function updateBox(a)
if not a._build_progress_layer then
a._scrollView=a._panel:getUIByName("ScrollView_progress")
a._build_progress_layer=LegionHallProgress:new()
a._build_progress_layer:regProgressBar(a._panel:getUIByName("ProgressBar_build"))
a._build_progress_layer:regProgressBarBg(a._panel:getUIByName("Image_progress_bg"))
a._build_progress_layer:regBoxContainer(a._panel:getUIByName("Panel_box"))
a._build_progress_layer:init()
a._scrollView:setInnerContainerSize(CCSize(a._build_progress_layer:getWidth(),90))
else
a._build_progress_layer:updateProgress()
end
end
_B(_M,"createEventTable",2599,"createTabSound",1920)
function getName(a)return g.panelNameConst.legionJiTianPanel end end)
_R("game/modules/legion/building/LegionTreadsCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionConst=_RC"LegionConst"
_label=nil
_index=nil
_size=nil
_data=nil
_B(_M,"dispose",3152)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clane_infoItem3")
a:addChild(a._panel)
a._size=a._panel:getSize()
a:setSize(a._size)
a:setTouchEnabled(false)
a._img_bg=a._panel:getUIByName("Image_bg")
end
_B(_M,"setData",3636)
function updateCell(a)
if a._index and a._index%2==0 then
a._img_bg:setVisible(false)
else
a._img_bg:setVisible(true)
end
if a._label~=nil then
a._label:removeFromParentAndCleanup(true)
end
a._label=RichText:create()
if a._data then
local b="FZYHK--GBK1-0.ttf"
local c=a._data["user"]
local d=a._data["info"]
local e=ccc3(0xff,0xec,0xd0)
if d and"table"==type(d)then
local f=d["time"]
local h=g.timeUtil:getDateByTime(tonumber(f))
local i=h.month
local j=h.day
local k=h.hour
local l=h.min
local m=""
if l<10 then
m=string.format("%d%d",0,l)
else
m=string.format("%d",l)
end
local n=string.format("[%d-%d %d:%s]",i,j,k,m)
local o=RichElementText:create(1,e,255,n,b,22)
a._label:pushBackElement(o)
end
local p=d["type"]
local q=lang("leion_member")
local r=lang(lang("legion_trends_"..p))
if tonumber(p)==LegionConst.LEGION_JOIN_TYPE then
q=lang("legion_congratulations")..q
end
local s=ccc3(0xff,0xec,0xd0)
local t=RichElementText:create(1,s,255,q,b,22)
a._label:pushBackElement(t)
local u=nil
if LegionConst.LEGION_APPOINT_TYPE==tonumber(p)or LegionConst.LEGION_KICK_TYPE==tonumber(p)then
u=d["uname"]or" "
else
if c and"table"==type(c)then
u=c["uname"]
end
end
if u then
local v=ccc3(0x25,0xa5,0xef)
u=" "..u.." "
local w=RichElementText:create(1,v,255,u,b,22)
a._label:pushBackElement(w)
end
local x=ccc3(0xff,0xec,0xd0)
local y=RichElementText:create(1,x,255,r,b,22)
a._label:pushBackElement(y)
local z=ccc3(0xff,0xec,0xd0)
local A=ccc3(0xff,0xec,0xd0)
if tonumber(p)<=LegionConst.LEGION_SENIOR_TYPE then
local B=d["contribute"]["type"]
local C=RichElementText:create(1,z,255,B,b,22)
a._label:pushBackElement(C)
local D=lang("legion_trends_contribute")
local E=RichElementText:create(1,z,255,D,b,22)
a._label:pushBackElement(E)
elseif LegionConst.LEGION_APPOINT_TYPE==tonumber(p)then
local F=d["setMember"]["newType"]
local G=g.databaseManager.clanPrivilegeReader:getNameByPost(F)
local H=RichElementText:create(1,A,255,G,b,22)
a._label:pushBackElement(H)
end
a._label:setAnchorPoint(ccp(0,0.5))
a._label:setPosition(ccp(10,a._size.height*0.5))
a:addChild(a._label)
end
end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/legion/building/LegionTrendsProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _info_data=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_LEGION_GETDYNAMICLIST end
_B(_M,"essentialData",37)
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
a._info_data=b
end
_B(_M,"getInfoData",55) end)
_R("game/modules/legion/building/LegionTrendsUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
LegionTrendsProxy=_RM"legion.building.LegionTrendsProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionTreadsCell=_RM"legion.building.LegionTreadsCell"
_proxy=nil
_B(_M,"dispose",3915)
function ctor(a)
super.ctor(a)
a._proxy=LegionTrendsProxy:ins()
a:initLayout()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_infoItem2")
a._listview=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,LegionTreadsCell,50,5,1,865)
end
_B(_M,"dataReady",2137) end)
_R("game/modules/legion/copy/LegionChapterItem",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
CCP_MAP={ccp(170,182),ccp(184,333),ccp(187,183),ccp(192,297),ccp(170,153)}
_chapter_id=nil
_proxy=nil
_can_attack=nil
_last_tip_str=nil
_index=nil
_attack_armature=nil
function dispose(a)
a._chapter_id=nil
a._proxy=nil
a._can_attack=nil
a._last_tip_str=nil
a._index=nil
a:removeBindable()
a:removeNoter()
super.dispose(a)
end
_B(_M,"removeBindable",1091)
function addBindable(a)
g.mainData.legionCopyData:bindSetter("_reward_state_change",a.updateRewardBox,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a.updateHpInfo,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a.receiveResetChapter,a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a:initLayout()
a:addBindable()
a:addNoter()
end
function initLayout(a)
a._container=Layout:create()
a:addChild(a._container)
a._panel=g.baseJsonUI:new("UI_clanCopy_copyItem")
a._container:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:getUIByName("Label_defeat"):setText(lang("legion_copy_defeated"))
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_chapter=a._panel:getUIByName("Label_chapter")
a._img_name=a._panel:getUIByName("Image_nameBg")
a._img_chapter=a._panel:getUIByName("Image_chapterBg")
a._btn_chapter=a._panel:getUIByName("Button_copy")
a._img_defeat=a._panel:getUIByName("Image_defeat")
a._img_box_tip=a._panel:getUIByName("Image_7")
g.util.addLabelStroke(a._lb_name,ccc3(0x26,0x17,0x17))
a._img_hp_bg=a._panel:getUIByName("Image_progressBg")
a._lb_hp=a._panel:getUIByName("Label_progress")
a._progress_hp=a._panel:getUIByName("ProgressBar_value")
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
a._btn_chapter:setScale(0.9)
if a._can_attack then
g.util:shader(a._btn_chapter,1,true,true)
else
g.util:shader(a._btn_chapter,1,true)
end
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_BACK)
else
local d=false
if c==TOUCH_EVENT_ENDED then
a:chapterHandler()
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d then
a._btn_chapter:setScale(1)
if a._can_attack then
g.util:shader(a._btn_chapter,0,true)
else
g.util:shader(a._btn_chapter,1,true)
end
end
end
end
a._btn_chapter:addTouchEventListener(b)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=tonumber(b:getData().id)
a._chapter_id=d
a._index=c
a:updateLayout()
a:updateCopyPassInfo()
a:updateRewardBox()
end
function updateLayout(a)
if not a._chapter_id then
return
end
local b=a._index%(#CCP_MAP)
if b==0 then b=5 end
a._container:setPosition(CCP_MAP[b])
local c=g.databaseManager.clanCopyReader:getChapterById(a._chapter_id)
local d=c["chapter"]
local e=c["name"]
local f=c["icon"]
local h=c["location"]
a._lb_name:setText(string.format("%s",e))
a._lb_chapter:setText(string.format("%s",d))
local i=string.format("%s%s.png",g.resPathConst.GameImage,f)
a._btn_chapter:loadTextures(i,i,i)
local j,k=a._proxy:checkCanAttackByChapterId(a._chapter_id)
a._can_attack=j
if j then
g.util:shader(a._panel,0,true)
else
g.util:shader(a._panel,1,true)
a._last_tip_str=k
end
end
function updateCopyPassInfo(a)
local b=g.mainData.legionCopyData:getCopyIsPassed(a._chapter_id)
local c=false
if b then
c=true
end
a._img_defeat:setVisible(c)
a:clearBuildingArmature()
if a._can_attack then
local d=g.databaseManager.clanCopyReader:getChapterById(a._chapter_id)
local e=g.util:split(d.icon,"_")[2]
a:initBuildingArmature(e)
end
a:updateRewardBox()
a:updateHpInfo()
a:updateAttackArmature()
end
function updateHpInfo(a)
local b=g.mainData.legionCopyData:getCopyIsPassed(a._chapter_id)
if a._can_attack and not b then
a._img_hp_bg:setVisible(true)
local c=g.mainData.legionCopyData:getHpInfoById(a._chapter_id)
if c then
local d=c["max_hp"]
local e=c["cur_hp"]
local f=e/d
a._lb_hp:setText(string.format("%d%%",f*100))
a._progress_hp:setPercent(f*100)
else
a._lb_hp:setText(string.format("%d%%",100))
a._progress_hp:setPercent(100)
end
else
a._img_hp_bg:setVisible(false)
end
end
function updateAttackArmature(a)
if a._attack_armature then
a._attack_armature:removeFromParentAndCleanup(true)
a._attack_armature=nil
end
local b=g.mainData.legionCopyData:getCopyIsPassed(a._chapter_id)
if a._can_attack then
if not b then
a._attack_armature=a:createAttackArmature()
a._attack_armature:setPosition(ccp(0,215))
a._panel:addNode(a._attack_armature)
end
end
end
function receiveResetChapter(a,b)
local c=b["data"]
if not c then
return
end
local d=c["copy_id"]
if d and d==a._chapter_id then
a:updateCopyPassInfo()
end
end
_B(_M,"createAttackArmature",4932)
function chapterHandler(a)
if not a._can_attack then
g.alertSuspend:showAlert(a._last_tip_str)
return
end
a._proxy:setCurOpenCopyId(a._chapter_id)
g.moduleManager.open(g.panelNameConst.legionStronghPanel,a._chapter_id)
end
function updateRewardBox(a)
local b=g.mainData.legionCopyData:checkCanGetBoxRewardById(a._chapter_id)
a._img_box_tip:setVisible(b)
a._img_box_tip:stopAllActions()
if b then
a:playBoxRewardTip()
end
end
_B(_M,"playBoxRewardTip",6444,"clearBuildingArmature",3314)
function initBuildingArmature(a,b)
if not b then
return
end
local c=a._btn_chapter:getSize()
local d=ccp(c.width*.5,c.height*.5)
b=string.format("fubenjianzhu_%s",b)
a._buildingArmature=CCArmature:create(b)
a._btn_chapter:addNode(a._buildingArmature)
local e=a._buildingArmature:getAnimation()
e:play(b)
end
_B(_M,"createTabEvent",533) end)
_R("game/modules/legion/copy/LegionChaptersSprite",function(...) module(...,_SU"BaseUI",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
LegionChapterItem=_RM"legion.copy.LegionChapterItem"
LegionCopyChapterBgItem=_RM"legion.copy.LegionCopyChapterBgItem"
LegionCopyChapterLineItem=_RM"legion.copy.LegionCopyChapterLineItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
_proxy=nil
function dispose(a)
a._proxy=nil
if a._list_bg_adapter then
a._list_bg_adapter:dispose()
end
if a._list_line_adapter then
a._list_line_adapter:dispose()
end
if a._list_chapter_adapter then
a._list_chapter_adapter:dispose()
end
a._list_bg_adapter=nil
a._list_line_adapter=nil
a._list_chapter_adapter=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_PASS,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a.receiveStronghInfo,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a.receiveResetChapter,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_PASS,a.receivePassChapter,a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a:initLayout()
a:addNoter()
end
function initLayout(a)
a._layout=g.baseJsonUI:new("UI_clanCopy_Bg")
a:addChild(a._layout)
local b=a._layout:getUIByName("ListView_bg")
local c=a._layout:getUIByName("ListView_line")
local d=a._layout:getUIByName("ListView_chapter")
if(g.layerManager.is_need_selfAdaptation_bg)then
local e=g.config.designSize
local f=e.width*g.layerManager.selfAdaptation_scaleX
local h=b:getSize()
b:setSize(CCSize(f,h.height))
b:setPositionX((e.width-f)/2)
local i=c:getSize()
c:setSize(CCSize(f,i.height))
c:setPositionX((e.width-f)/2)
local j=d:getSize()
d:setSize(CCSize(f,j.height))
d:setPositionX((e.width-f)/2)
end
a._list_bg_adapter=ListViewWithBaseCellAdapter:new()
a._list_bg_adapter:regUI(b,LegionCopyChapterBgItem,341)
a._list_line_adapter=ListViewWithBaseCellAdapter:new()
a._list_line_adapter:regUI(c,LegionCopyChapterLineItem,341)
a._list_chapter_adapter=ListViewWithBaseCellAdapter:new()
a._list_chapter_adapter:regUI(d,LegionChapterItem,341)
a._list_chapter_adapter:regScorllViewEventCb(a.scrollHandler,a)
end
function scrollHandler(a)
local b=a._list_chapter_adapter:getCurrentScrollPercent()
if b and tonumber(b)>=0 then
a._list_bg_adapter:jumpToPercent(b)
a._list_line_adapter:jumpToPercent(b)
end
end
function updateLayout(a)
local b=a._proxy:getShowChapters()
local c=g.mainData.legionCopyData:getFinishedMaxId()or 0
local d={}
local e={}
local f=#b
local h=1
for i,j in ipairs(b)do
if j==c then h=i end
local k=ListViewUnfixedWidthDto:new()
local l=i%5
k:setData({id=j,isLast=(i==f)})
d[i]=k
table.insert(e,i)
end
if f<4 then
for m=f+1,4 do
table.insert(e,m)
end
end
a._list_bg_adapter:resetData(e)
a._list_line_adapter:resetData(d)
a._list_chapter_adapter:resetData(d)
if h>1 then
h=h-1
end
a._list_chapter_adapter:selectedIndex(h)
a._list_bg_adapter:selectedIndex(h)
a._list_line_adapter:selectedIndex(h)
end
function updateChapterItem(a,b)
if not b then
return
end
local c=a._proxy:getShowChapters()
for d,e in ipairs(c)do
if e==b then
local f=a._list_chapter_adapter:getCellByIndex(d)
if f then
f:updateCopyPassInfo()
end
break
end
end
end
_B(_M,"receiveStronghInfo",3522,"receiveResetChapter",3522,"receivePassChapter",3522,"createInstance",239) end)
_R("game/modules/legion/copy/LegionCopyAlertAllFightPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
_proxy=nil
_B(_M,"dispose",1652)
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a:dataReady()
end
function dataReady(a)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_allAttack")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_copy_tuji"))
local c=g.databaseManager.clanReader:getClanCopyTujiAddTimes()
local d=string.format("%s%d","number_",c)
a._panel:getUIByName("Label_des"):setText(string.format(lang("legion_copy_all_fight_des3"),lang(d)))
local e=a._panel:getUIByName("Label_des1")
e:setText(lang("legion_copy_all_fight_des1"))
local f=a._panel:getUIByName("Label_des2")
f:setText(lang("legion_copy_all_fight_des2"))
local h=a._panel:getUIByName("Panel_icon")
local i=g.databaseManager.clanReader:getClanCopyTujiCost()
local j=0
local k=0
local l=0
for m,n in pairs(i)do
local o=n[1]
local p=n[2]
local q=g.priceIconFactory:getPriceIconPath(o)
local r=g.priceIconFactory:getPriceNameByTypeAndID(o)
if q and r then
local s=ImageView:create()
s:loadTexture(q)
h:addChild(s)
s:setAnchorPoint(ccp(0,0.5))
local t=s:getContentSize()
j=t.height
s:setPosition(ccp(k,j*0.5))
k=k+t.width+5
local u=Label:create()
u:setFontSize(20)
u:setColor(ccc3(0xbf,0xa2,0x75))
u:setAnchorPoint(CCPoint(0,0.5))
u:setText(string.format("%d",p))
u:setPosition(ccp(k,j*0.5))
h:addChild(u)
k=k+u:getContentSize().width+l
end
end
local v=ccp(e:getPosition())
h:setContentSize(CCSize(k,j))
v.x=v.x+e:getContentSize().width
h:setPosition(ccp(v.x,32))
v.x=v.x+k+5
f:setPosition(ccp(v.x,v.y))
a._btn_confirm=a._panel:getUIByName("Button_confirm")
a._btn_cancel=a._panel:getUIByName("Button_cancel")
a._btn_confirm:setTitleText(lang("ok"))
a._btn_cancel:setTitleText(lang("cancel"))
a._btn_confirm:enableTitleStroke(ccc3(0,0,0),1,true)
a._btn_cancel:enableTitleStroke(ccc3(0,0,0),1,true)
end
function sureHandler(a)
local b=a._proxy:sendTuji()
if b then
a:close()
end
end
function createEventTable(a)
local b={}
b["Button_confirm"]=function()a:sureHandler()end
b["Button_cancel"]=function()a:close()end
return b
end
_B(_M,"createTabSound",3349)
function getName(a)return g.panelNameConst.legionCopyAlertAllFightPanel end end)
_R("game/modules/legion/copy/LegionCopyBoxCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
LegionConst=_RC"LegionConst"
_proxy=nil
_all_items=nil
_cur_reward_type=nil
function dispose(a)
a._proxy=nil
a:removeAllItems()
a._all_items=nil
a._cur_reward_type=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a._panel=g.baseJsonUI:new("UI_clanCopy_tresure_cell")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._btn_box1=a._panel:getUIByName("Button_box1")
a._btn_box2=a._panel:getUIByName("Button_box2")
a._btn_box3=a._panel:getUIByName("Button_box3")
a._btn_box4=a._panel:getUIByName("Button_box4")
local b=a._panel:getUIByName("Label_name".. 1)
g.util.addLabelStroke(b)
b=a._panel:getUIByName("Label_name".. 2)
g.util.addLabelStroke(b)
b=a._panel:getUIByName("Label_name".. 3)
g.util.addLabelStroke(b)
b=a._panel:getUIByName("Label_name".. 4)
g.util.addLabelStroke(b)
end
function setData(a,b,c)super.setData(a,b,c)a:updateCell(b)end
function updateCell(a,b)
a._data=b
if not a._data then
return
end
a:removeAllItems()
local c=function(b,c)
local d=b:getTag()
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
a:boxHandler(d)
end
end
local d=#b
a._cur_reward_type=a._proxy:getPanelRewardType()
local e=false
if LegionConst.LEGION_COPY_YESTERDAY_REWARD==a._cur_reward_type then
e=true
end
local f=a._proxy:getCurOpenCopyId()
for h,i in pairs(b)do
local j=a._panel:getUIByName("Button_box"..h)
j:addTouchEventListener(c)
local k=a._panel:getUIByName("Label_name"..h)
local l=i["index"]
local m=g.mainData.legionCopyData:getBoxRewardByPos(f,l,e)
if m then
local n=m["user_name"]
j:setVisible(true)
j:setTouchEnabled(false)
j:setBright(false)
k:setText(n)
a:initItemsByIndexAndPos(h,m)
else
j:setTag(l)
j:setBright(true)
j:setVisible(true)
j:setTouchEnabled(true)
k:setText(" ")
end
end
local o=a._proxy:getPerLineNum()
for p=d+1,o do
local q=o-p
local r=a._panel:getUIByName("Button_box"..p)
r:setVisible(false)
r:setTouchEnabled(false)
end
end
function removeAllItems(a)
if not a._all_items then
a._all_items={}
return
end
for b,c in pairs(a._all_items)do
c:removeFromParentAndCleanup(true)
end
a._all_items={}
end
function initItemsByIndexAndPos(a,b,c)
if not c or not b then
return
end
local d=a._panel:getUIByName("Panel_item"..b)
local e=c["reward_id"]
local f=g.databaseManager.clanCopyRewardReader:getRewardById(e)
local h=f["reward"]
local i=0
local j=0
local k=10
for l,m in pairs(h)do
local n=g.priceIconFactory:createIconByTable(m,g.priceTypeConst.TYPE_4,true,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
n:setPosition(ccp(i,j))
d:addChild(n)
i=i+n:getSize().width+k
table.insert(a._all_items,n)
end
end
function boxHandler(a,b)
local c=a._proxy:getCurOpenCopyId()
local d=false
if LegionConst.LEGION_COPY_TODAY_REWARD==a._cur_reward_type then
d=true
end
local e={}
e["pos"]=b
e["is_today"]=d
sendNotification(g.noteConst.NOTE_LEGION_COPY_GET_BOX_REWARD,e)
end
_B(_M,"createEventTable",533,"createTabSound",533) end)
_R("game/modules/legion/copy/LegionCopyBoxPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
LegionConst=_RC"LegionConst"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCopyBoxCell=_RM"legion.copy.LegionCopyBoxCell"
_proxy=nil
_chapter_id=nil
_reward_type=nil
function dispose(a)
a._proxy=nil
a._chapter_id=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._reward_type=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_BOX_REWARD,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_GET_BOX_REWARD,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a)
end
_B(_M,"ctor",4026)
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_COPY_BOX_REWARD,a.updateBoxReward,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_GET_BOX_REWARD,a.boxClickHandler,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a.updateAllPanel,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a.updateAllPanel,a)
end
function dataReady(a)
if not a._chapter_id then
return
end
a:initLayout()
a:updateAllPanel()
a:addNoter()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_treasure")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_copy_cangbaoge"))
a._img_des_bg=a._panel:getUIByName("Image_bg_des")
local c=a._panel:getUIByName("Label_5")
c:setText(lang("legion_copy_box_reward_tip"))
a._btn_today=a._panel:getUIByName("Button_reward_today")
a._btn_yesterday=a._panel:getUIByName("Button_reward_yesterday")
a._btn_today:setTitleText(lang("legion_copy_reward_today"))
a._btn_yesterday:setTitleText(lang("legion_copy_reward_yesterday"))
a._img_today_red=a._panel:getUIByName("Image_red1")
a._img_yesterday_red=a._panel:getUIByName("Image_red2")
a.tabButtons=TabButtonList:new()
local d={}
d[a._btn_today]=function()a:todayHandler()end
d[a._btn_yesterday]=function()a:yesterdayHandler()end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setButtons(d)
a.tabButtons:setDefaultSelect(a._btn_today)
a.tabButtons:setAllDefaultSound()
a._list_view=a._panel:getUIByName("ListView_box")
a._reward_type=LegionConst.LEGION_COPY_TODAY_REWARD
a._proxy:setPanelRewardType(a._reward_type)
a._list_adapter=nil
end
function updateAllPanel(a)a:updateList()a:updateBoxRed()end
function updateList(a)
if not a._list_adapter then
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,LegionCopyBoxCell,170,20)
end
local b={}
if LegionConst.LEGION_COPY_TODAY_REWARD==a._reward_type then
b=a._proxy:getTodayBoxReward(a._chapter_id)
elseif LegionConst.LEGION_COPY_YESTERDAY_REWARD==a._reward_type then
b=a._proxy:getYesterdayBoxReward(a._chapter_id)
end
a._list_adapter:resetData(b)
a._list_adapter:jumpToPercent(0)
end
function updateBoxRed(a)
local b=g.mainData.legionCopyData:checkCanGetTodayBoxRewardById(a._chapter_id)
a._img_today_red:setVisible(b)
local c=g.mainData.legionCopyData:checkCanGetLstRewardById(a._chapter_id)
a._img_yesterday_red:setVisible(c)
end
function updateBoxReward(a,b)
local c=b["data"]
if not c then
return
end
local d=c["index"]
local e=c["copy_id"]
local f=c["is_today"]
if not e or not d then
return
end
if a._chapter_id~=e then
return
end
if f and a._reward_type==LegionConst.LEGION_COPY_TODAY_REWARD then
local g=a._proxy:getPerLineNum()
local h=math.ceil(d/g)
local i=a._proxy:getTodayBoxReward(a._chapter_id)
local j=i[h]
if a._list_adapter then
a._list_adapter:changeDataAtIndex(h,j)
end
elseif not f and a._reward_type==LegionConst.LEGION_COPY_YESTERDAY_REWARD then
local k=a._proxy:getPerLineNum()
local l=math.ceil(d/k)
local m=a._proxy:getYesterdayBoxReward(a._chapter_id)
local n=m[l]
if a._list_adapter then
a._list_adapter:changeDataAtIndex(l,n)
end
end
a:updateBoxRed()
end
function boxClickHandler(a,b)
local c=b["data"]
local d=c["pos"]
local e=c["is_today"]
if e then
a._proxy:sendGetBoxReward(a._chapter_id,d)
else
a._proxy:sendGetYesterdayBoxReward(a._chapter_id,d)
end
end
function todayHandler(a)
a._img_des_bg:setVisible(true)
a._reward_type=LegionConst.LEGION_COPY_TODAY_REWARD
a._proxy:setPanelRewardType(a._reward_type)
a:updateList()
end
function yesterdayHandler(a)
a._img_des_bg:setVisible(false)
a._reward_type=LegionConst.LEGION_COPY_YESTERDAY_REWARD
a._proxy:setPanelRewardType(a._reward_type)
a:updateList()
end
_B(_M,"previewHandler",1720)
function getRewardHandler(a)a._proxy:sendGetBaseReward(a._chapter_id)end
function createEventTable(a)
local b={}
b["Button_preview"]=function()a:previewHandler()end
return b
end
_B(_M,"createTabSound",1961)
function getName(a)return g.panelNameConst.legionCopyBoxPanel end end)
_R("game/modules/legion/copy/LegionCopyBuyAttackNumPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a._left_buy_num=a._proxy:getCanBuyAttackTimes()
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
end
_B(_M,"initLayout",7718,"updateBuyNum",7737)
function onButtonConfirm(a)
if a._all_cost>g.mainData.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
if a._buy_num>0 then
a._proxy:sendBuyAttackTimes(a._buy_num,a._all_cost,function()
a:close()
end)
end
end
end
_B(_M,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6926,"createTabSound",4876)
function getName(a)return g.panelNameConst.legionCopyBuyAttackNumPanel end end)
_R("game/modules/legion/copy/LegionCopyChapterBgItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a._img_road=ImageView:create()
a._img_road:setAnchorPoint(ccp(0,0.5))
a._img_road:setPositionY(384)
a:addChild(a._img_road)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=c%5
if d==0 then d=5 end
a._img_road:loadTexture(string.format("%scopyRoad/road_bg%d.jpg",g.resPathConst.GameImage,d))
end end)
_R("game/modules/legion/copy/LegionCopyChapterLineItem",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),ccp(187+75,183+51),ccp(192+75,297-70),ccp(170+55,153+10)}
_chapter_id=nil
_proxy=nil
_index=nil
_data=nil
function dispose(a)
a._chapter_id=nil
a._proxy=nil
a._index=nil
a._data=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a._img_road=ImageView:create()
a._img_road:setAnchorPoint(ccp(0,0))
a:addChild(a._img_road)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b:getData()
local d=tonumber(a._data.id)
a._chapter_id=d
a._index=c
a:updateLayout()
end
function updateLayout(a)
local b=a._index%5
if b==0 then b=5 end
a._img_road:setPosition(CCP_MAP[b])
a._img_road:loadTexture(string.format("%scopyRoad/road_%d.png",g.resPathConst.GameImage,b))
a._isLast=a._data.isLast
a._img_road:setVisible(not a._isLast)
local c=g.databaseManager.clanCopyReader:getChapterById(a._chapter_id)
local d=c["require_copy_id"]
if not a._isLast then
local e=a._proxy:checkCanAttackByChapterId(d)
if not e then
g.util:shader(a._img_road,1,true)
end
end
end end)
_R("game/modules/legion/copy/LegionCopyEnterFightPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
_proxy=nil
_strongh_id=nil
function dispose(a)
a._proxy=nil
a._strongh_id=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a)
end
function ctor(a,b,c)
super.ctor(a)
a._strongh_id=c
a._proxy=LegionCopyProxy:ins()
a:dataReady()
a:addNoter()
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a.receiveUpdateStrongh,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a.updateHpInfo,a)
end
function dataReady(a)
a:initLayout()
a:updateHpInfo()
a:setOutSideClose(true)
end
function initLayout(a)
if not a._strongh_id then
return
end
a._panel=g.baseJsonUI:new("UI_clanCopy_strongh_fight")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._panel:getUIByName("Label_life"):setText(lang("legion_copy_life"))
a._panel:getUIByName("Label_defeat"):setText(string.format("%s：",lang("legion_copy_fight_reward")))
a._panel:getUIByName("Label_kill"):setText(string.format("%s：",lang("legion_copy_kill_reward")))
local b=g.databaseManager.clanStronghReader:getStronghById(a._strongh_id)
a._panel:getUIByName("Label_name"):setText(b["name"])
local c=b["force"]
local d=a._panel:getUIByName("Image_country")
d:setScale(0.55)
local e=a._panel:getUIByName("Image_icon")
local f=b["head"]
local h=ImageView:create()
h:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,f))
h:setScale(0.8)
e:addChild(h)
local i=a._panel:getUIByName("Label_describe")
i:setText("")
a._lb_life=a._panel:getUIByName("Label_progress")
a._progress_life=a._panel:getUIByName("ProgressBar_life")
a._img_up=a._panel:getUIByName("Image_up")
local j=a._panel:getUIByName("Panel_reward")
local k=b["base_reward"]
a:updateRewardItem(j,k,ccp(0,0),ccp(0,106))
local l=b["kill_reward"]
a:updateRewardItem(j,l,ccp(0,0),ccp(0,50))
local m=a._panel:getUIByName("Button_fight")
m:setTitleText(lang("challenge"))
g.util.addLabelStroke(a._lb_life,ccc3(0x26,0x17,0x17))
m:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local n=a._proxy:getCurOpenCopyId()
local o=g.mainData.legionCopyData:getChapterStronghInfoById(n,a._strongh_id)
local p=o["force"]
local q=string.format("%s%s.png",g.resPathConst.CountryIcon,a:getCountryIcon(p))
d:loadTexture(q)
local r=b["attr_add"]
local s=r[1][1]
local t=r[1][2]
local u=g.databaseManager.affixReader:getAffixNameById(s)
local v=a:getCountryName(p)
local w=string.format("%d%%",t*100/10000)
local x=string.format(lang("legion_copy_force_add_att_tip"),v,w)
i:setText(x)
a._btn_fight=m
a._btn_sweep=a._panel:getUIByName("Button_sweep")
a._btn_sweep:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local y=g.databaseManager.clanReader:getSweepLevel()
if g.mainData.userdata.level<y then
a._btn_sweep:setVisible(false)
a._btn_fight:setPositionX(569)
else
a._btn_sweep:setVisible(true)
a._btn_fight:setPositionX(450)
end
end
function updateRewardItem(a,b,c,d,e)
if not b or not c then
return
end
e=e or ccp(0,0)
d=d or ccp(0,0)
local f=20
local h=20
for i,j in pairs(c)do
local k=j[1]
local l=g.priceIconFactory:getPriceIconPath(k)
if l then
local m=g.priceIconFactory:getPriceNameByTypeAndID(k)
local n=j[3]
local o=ImageView:create()
o:loadTexture(l)
b:addChild(o)
o:setAnchorPoint(ccp(0,0.5))
o:setPosition(e)
e.x=e.x+o:getContentSize().width+10
local p=Label:create()
p:setFontSize(22)
p:setColor(ccc3(0xce,0xba,0xad))
p:setAnchorPoint(CCPoint(0,0.5))
p:setText(string.format("%s%d",m,n))
p:setPosition(e)
b:addChild(p)
e.x=e.x+h+p:getSize().width
else
local q=g.priceIconFactory:createIconByTable(j,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
q:setPosition(d)
b:addChild(q)
d.x=d.x+q:getSize().width+f
end
end
end
function updateHpInfo(a)
local b=a._proxy:getCurOpenCopyId()
local c=g.mainData.legionCopyData:getChapterStronghInfoById(b,a._strongh_id)
local d=c["cur_hp"]
local e=c["max_hp"]
a._lb_life:setText(string.format("%s/%s",d,e))
a._progress_life:setPercent(d*100/e)
end
function receiveUpdateStrongh(a,b)
local c=a._proxy:getCurOpenCopyId()
local d=b["data"]
local e=d["copy_id"]
local f=d["strongh_id"]
if e and f and c==e and a._strongh_id==f then
a:updateHpInfo()
end
end
_B(_M,"getCountryIcon",4312)
function getCountryName(a,b)
local c={}
c[1]=lang("country_wei")
c[2]=lang("country_shu")
c[3]=lang("country_wu")
c[4]=lang("country_qun")
return c[b]
end
function fightHandler(a)
local b=a._proxy:getCurOpenCopyId()
a._proxy:sendAttack(b,a._strongh_id)
end
function sweepHandler(a)
local b=a._proxy:getCurOpenCopyId()
if a._proxy:checkCanSweep(b,a._strongh_id)then
g.moduleManager.open(g.panelNameConst.legionStronghSweepChooseNumPanel,{b,a._strongh_id})
end
end
function createEventTable(a)
local b={}
b["Button_fight"]=function()a:fightHandler()end
b["Button_sweep"]=function()a:sweepHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_fight"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Button_sweep"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backPanel(a)super.backPanel(a)a:updateHpInfo()end
function getName(a)return g.panelNameConst.legionCopyEnterFightPanel end end)
_R("game/modules/legion/copy/LegionCopyPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
LegionChaptersSprite=_RM"legion.copy.LegionChaptersSprite"
CopyConsts=_RM"copy.CopyConsts"
_proxy=nil
CHAPTER_ARMATURE_1="copy/fubenjianzhu_huangjinjun"
CHAPTER_ARMATURE_2="copy/fubenjianzhu_hulaoguan"
CHAPTER_ARMATURE_3="copy/fubenjianzhu_huoshaoluoyang"
CHAPTER_ARMATURE_4="copy/fubenjianzhu_shuiyanxiapi"
CHAPTER_ARMATURE_5="copy/fubenjianzhu_sunjianzhisi"
CHAPTER_ARMATURE_6="copy/fubenjianzhu_taoyuancun"
CHAPTER_ARMATURE_7="copy/fubenjianzhu_yuanshuchengdi"
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
function dispose(a)
a._proxy=nil
a:removeAllSprite()
a:removeBindable()
a:removeNoter()
a:removeRes()
g.assetManager:removeSpriteFrameByName("UI_clan")
g.assetManager:removeSpriteFrameByName("clanBuilding")
super.dispose(a)
end
function removeBindable(a)g.mainData.legionCopyData:unbindSetter("_finished_max_id",a)end
function addBindable(a)
g.mainData.legionCopyData:bindSetter("_finished_max_id",a.initChapterSprite,a)
end
_B(_M,"removeNoter",859)
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a.initChapterSprite,a)
end
function removeRes(a)
g.assetManager:removeRes(CHAPTER_ARMATURE_1)
g.assetManager:removeRes(CHAPTER_ARMATURE_2)
g.assetManager:removeRes(CHAPTER_ARMATURE_3)
g.assetManager:removeRes(CHAPTER_ARMATURE_4)
g.assetManager:removeRes(CHAPTER_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_6)
g.assetManager:removeRes(CHAPTER_ARMATURE_7)
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
end
function loadRes(a)
g.assetManager:loadRes(CHAPTER_ARMATURE_1)
g.assetManager:loadRes(CHAPTER_ARMATURE_2)
g.assetManager:loadRes(CHAPTER_ARMATURE_3)
g.assetManager:loadRes(CHAPTER_ARMATURE_4)
g.assetManager:loadRes(CHAPTER_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_6)
g.assetManager:loadRes(CHAPTER_ARMATURE_7)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
end
function ctor(a)
super.ctor(a)
g.assetManager:addSpriteFrameByName("UI_clan")
g.assetManager:addSpriteFrameByName("clanBuilding")
a._proxy=LegionCopyProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:loadRes()
a:initLayout()
a:initChapterSprite()
a:addBindable()
a:addNoter()
a:panelReady()
end
function showFinished(a)
super.showFinished(a)
g.moduleManager.open(g.panelNameConst.copyEnterPanel,{kind=CopyConsts.COPY_KIND_GUILD})
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_copy")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._panel_bg=a._panel:getUIByName("Panel_bg")
a._img_tips=a._panel:getUIByName("Image_tips")
a._btn_target=a._panel:getUIByName("Button_target")
local b=a._panel:getUIByName("Label_5")
b:setText(lang("legion_copy_target_title"))
local c=g.mainData.legionData:getGuildMemberType()
local d=g.databaseManager.clanPrivilegeReader:canResetCopy(c)
a._btn_target:setVisible(d)
a._img_tips:setVisible(d)
end
function initChapterSprite(a)
if not a._chapter_sprite or tolua.isnull(a._chapter_sprite)then
a._chapter_sprite=LegionChaptersSprite:new()
a._panel_bg:addChild(a._chapter_sprite)
end
a._chapter_sprite:updateLayout()
end
function removeAllSprite(a)
if a._chapter_sprite then
a._chapter_sprite:dispose()
a._chapter_sprite:removeFromParentAndCleanup(true)
a._chapter_sprite=nil
end
end
_B(_M,"playTargetTips",2)
function targetHandler(a)g.moduleManager.open(g.panelNameConst.legionCopyTargetPanel)end
_B(_M,"closeHandler",143)
function createEventTable(a)
local b={}
b["Button_target"]=function()a:targetHandler()end
b["Button_back"]=function()a:closeHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_target"]=g.soundConst.SOUND_JIAOFEI
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function backPanel(a)super.backPanel(a)a:initChapterSprite()end
function getName(a)return g.panelNameConst.legionCopyPanel end end)
_R("game/modules/legion/copy/LegionCopyProxy",function(...) module(...,_SC"BaseProxy",_PS)LegionConst=_RC"LegionConst"_ins=nil _per_line_num=nil _today_box_data=nil _yesterday_box_data=nil _panel_reward_type=nil _cur_open_copy_id=nil _sweep_buy_num_tag=true _sweep_data=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._per_line_num=4 a.Can_Add_Not_Finish=1 end
_B(_M,"_moduleRequestMethodName",3)
function essentialData(a)return{g.mainData.legionCopyData}end
_B(_M,"parseData",36)
function getPanelRewardType(a)return a._panel_reward_type end
function setPanelRewardType(a,b)a._panel_reward_type=b end
function getCurOpenCopyId(a)return a._cur_open_copy_id end
function setCurOpenCopyId(a,b)a._cur_open_copy_id=b end
function getShowChapters(a)local b=a:getCanAttackChapters()local c=g.mainData.legionCopyData:getFinishedMaxId()local d=g.databaseManager.clanCopyReader:getChapterById(c)local e=d.require_copy_id if e then table.insert(b,e)end return b end
function getCanAttackChapters(a)local b=g.mainData.legionCopyData:getFinishedMaxId()local c=b local d={}while c do table.insert(d,c)local e=g.databaseManager.clanCopyReader:getChapterById(c)c=e.preposition_copy_id end local f=function(a,b)return a<b end table.sort(d,f)return d end
function getContryIcon(a,b)local c={}c[1]="public_icon_wei"c[2]="public_icon_shu"c[3]="public_icon_wu"c[4]="public_icon_qun"local d=c[b]return string.format("%s%s.png",g.resPathConst.PublicSourceIcon,d)end
function checkCanAttackByChapterId(a,b)if not b then return end local c=g.databaseManager.clanCopyReader:getChapterById(b)local d=c.clan_level_limit local e=g.mainData.legionData:getGuildLevel()local f=""if d>e then f=string.format(lang"legion_copy_open_limit",d)return false,f end local h=g.mainData.legionCopyData:getFinishedMaxId()local i=h while i do if i==b then return true else local j=g.databaseManager.clanCopyReader:getChapterById(i)i=j.preposition_copy_id end end local k=c.preposition_copy_id local l=g.databaseManager.clanCopyReader:getChapterById(k)return false,string.format(lang"legion_copy_need_defeat_copy",l.chapter)end
function getCanResetPostTip(a)local b=g.databaseManager.clanPrivilegeReader:getAllPostID()local c=""local d=""local e for f,h in pairs(b)do local i=g.databaseManager.clanPrivilegeReader:canResetCopy(h)local j=g.databaseManager.clanPrivilegeReader:getNameByPost(h)if i then if e then d=string.format(" %s%s",d,j)else d=string.format("%s%s",d,j)e=true end end end return d end
function checkCanReset(a,b)if not g.mainData.legionData:getGuildID()then g.tipsManager:showTextTips(lang"legion_have_quit_legion")return end local c=g.mainData.legionData:getGuildMemberType()local d=g.databaseManager.clanPrivilegeReader:canResetCopy(c)local e=""if not d then local f=a:getCanResetPostTip()e=string.format(lang"legion_copy_reset_tips",f)if b then g.alertSuspend:showAlert(e)end return false,e end local h=g.mainData.legionCopyData:getResetCount()local i=g.databaseManager.clanReader:getMaxResetNumber()if h>=i then e=lang"legion_less_reset_times_tip"if b then g.alertSuspend:showAlert(e)end return false,e end return true,e end
function sendResetCopy(a,b)if not a:checkCanReset(true)then return end g.network:sendMsg(g.netConst.CS_LEGION_COPY_RESET,function(c,d)a:onSuccessReset(c,b)end,{b})return true end
function onSuccessReset(a,b,c)if"not_In_Guild"==b then g.mainData.legionData:quitLegion()return elseif"countLimit"==b then g.alertSuspend:showAlert(lang"legion_less_reset_times_tip")elseif"autoTime"==b then g.alertSuspend:showAlert(lang"legion_copy_is_auto_reset")elseif"ok"==b then g.alertSuspend:showAlert(lang"legion_reset_success")end end
function getCanTujiTips(a)local b=g.databaseManager.clanPrivilegeReader:getAllPostID()local c=""local d=""local e for f,h in pairs(b)do local i=g.databaseManager.clanPrivilegeReader:canLegionTuji(h)local j=g.databaseManager.clanPrivilegeReader:getNameByPost(h)if i then if e then d=string.format(" %s%s",d,j)else d=string.format("%s%s",d,j)e=true end end end return string.format(lang"legion_copy_can_tuji_tips",d)end
function sendAutoReset(a,b)local c=g.mainData.legionCopyData:getIsAutoReset()if c==b then return end local d=0 if b then d=1 end g.network:sendMsg(g.netConst.CS_LEGION_COPY_AUTO_RESET,function(c,d)a:onSucceessAutoReset(c,b)end,{d})end
function onSucceessAutoReset(a,b,c)if"ok"==b then g.mainData.legionCopyData:setIsAutoReset(c)end end
function getStronghPos(a)return{{44,145},{286,36},{175,350},{536,65},{797,154},{732,366}}end
function getPerLineNum(a)return a._per_line_num end
function initBoxReward(a,b,c)if not b then return end local d=0 local e if c then e=g.mainData.legionCopyData:getTodayBoxRewardInfo(b)else e=g.mainData.legionCopyData:getYesterdayBoxRewardInfo(b)end if e then d=e.max_num end local f=0 if d and d>0 then f=d else local h=g.databaseManager.clanCopyReader:getChapterById(b)local i=h.reward for j,k in pairs(i)do local l=k[2]f=f+l end end local m={}local n=math.floor(f/a._per_line_num)for o=1,n do local p={}for q=1,a._per_line_num do local r={}r.index=(o-1)*a._per_line_num+q table.insert(p,r)end table.insert(m,p)end local s=f-n*a._per_line_num if s>0 then local t={}for u=1,s do local v={}v.index=n*a._per_line_num+u table.insert(t,v)end table.insert(m,t)end return m end
function getTodayBoxReward(a,b)if not b then return{}end if not a._today_box_data or not a._today_box_data[b]then if not a._today_box_data then a._today_box_data={}end a._today_box_data[b]=a:initBoxReward(b,true)or{}end return a._today_box_data[b]end
function getYesterdayBoxReward(a,b)if not b then return{}end if not a._yesterday_box_data or not a._yesterday_box_data[b]then if not a._yesterday_box_data then a._yesterday_box_data={}end a._yesterday_box_data[b]=a:initBoxReward(b)or{}end return a._yesterday_box_data[b]end
function getReviewRewardByChapter(a,b)if b then local c=g.databaseManager.clanCopyReader:getChapterById(b)local d=c.reward_preview local e={}for f,h in pairs(d)do local i=h[1]local j=h[2]local k=g.databaseManager.clanCopyRewardReader:getRewardById(i)local l=k.reward for m,n in pairs(l)do local o={}o[1]=n[1]o[2]=n[2]o[3]=n[3]o[4]=string.format("%s:%d",lang"num",j)table.insert(e,o)end end return e end return{}end
function checkCanTuji(a,b)if not g.mainData.legionData:getGuildID()then g.tipsManager:showTextTips(lang"legion_have_quit_legion")return end local c=g.mainData.legionCopyData:getCopyIsTuji()if c then g.alertSuspend:showAlert(lang"legion_copy_has_tujied")return end local d=g.mainData.legionData:getGuildMemberType()local e=g.databaseManager.clanPrivilegeReader:canLegionTuji(d)if not e then local f=a:getCanTujiTips()g.alertSuspend:showAlert(f)return end if not b then local h=g.databaseManager.clanReader:getClanCopyTujiCost()local i=g.spendManager:checkIsEnoughByFixTb(h,true)if not i then return end end return true end
function sendTuji(a)if not a:checkCanTuji()then return end g.network:sendMsg(g.netConst.CS_LEGION_COPY_ALL_FIGHT,function(b,c)a:onResponseTuji(b)end)return true end
function onResponseTuji(a,b)if"not_In_Guild"==b then g.mainData.legionData:quitLegion()return end g.alertSuspend:showAlert(string.format(lang"legion_copy_tuji_sucess_tip"))AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.mainData.legionCopyData:setCopyIsTuji(true)local c=g.databaseManager.clanReader:getClanCopyTujiCost()g.spendManager:spendByFixTb(c)sendNotification(g.noteConst.NOTE_LEGION_COPY_TUJI)end
function getHaveBuyTimes(a)return g.mainData.legionCopyData:getBuyAttckTimes()end
function getCanBuyAttackTimes(a)local b=g.mainData.userdata.vip local c=g.databaseManager.vipReader:getBuyClanCopyAttackLimit(b)local d=g.mainData.legionCopyData:getBuyAttckTimes()return math.max(c-d,0)end
function getNextVipAndTimes(a)local b=g.mainData.userdata.vip local c=g.databaseManager.vipReader:getBuyClanCopyAttackLimit(b)local d=g.databaseManager.vipReader:getMaxVipLevel()for e=b+1,d do local f=g.databaseManager.vipReader:getBuyClanCopyAttackLimit(e)if f>c then return e,f end end end
function getBuyAttackTimesCost(a)local b=g.databaseManager.clanReader:getBuyTimesCost()local c=g.mainData.legionCopyData:getBuyAttckTimes()for d,e in pairs(b)do local f=e[1]local h=e[2]if f>=c then return h end end end
function getCostBuyTimes(a,b)local c=g.databaseManager.clanReader:getBuyTimesCost()for d,e in pairs(c)do local f=e[1]if b<=f then return e[2]end end end
function sendBuyAttackTimes(a,b,c,d)if not g.mainData.legionData:getGuildID()then g.tipsManager:showTextTips(lang"legion_have_quit_legion")return end g.network:sendMsg(g.netConst.CS_LEGION_COPY_BUY_ATK_NUM,function(e,f)a:onResponseBuyAttackTimes(e,b,c)if d then d()end end,{b})end
function onResponseBuyAttackTimes(a,b,c,d)if"not_In_Guild"==b then g.mainData.legionData:quitLegion()return end local e={g.priceTypeConst.GOLD,d}g.spendManager:spendByFixSingleData(e)g.mainData.legionCopyData:addBuyAttackTimes(c)sendNotification(g.noteConst.NOTE_LEGION_COPY_UPDATE_ATTACK_TIMES)end
function sendGetBoxReward(a,b,c)if not b then return end if not g.mainData.legionData:getGuildID()then g.tipsManager:showTextTips(lang"legion_have_quit_legion")return end local d=g.mainData.legionCopyData:getCopyIsGetReward(b)if d then g.alertSuspend:showAlert(lang"legion_copy_has_get_reward")return end local e=g.mainData.legionCopyData:getCopyIsPassed(b)if not e then g.alertSuspend:showAlert(lang"legion_copy_need_pass_get_reward")return end local f=g.mainData.legionCopyData:getTodayBoxRewardInfo(b)if f then local h=f.max_num if c>h then g.alertSuspend:showAlert(lang"legion_box_cannot_get")return end else return end if g.mainData.bagData:bagIsFullByBagID(g.bagConsts.DB_BAG_SPIRIT)then return end g.network:sendMsg(g.netConst.CS_LEGION_COPY_GET_BOX_REWARD,function(c,d)a:onResponseBoxReward(c,b)end,{b,c})end
function onResponseBoxReward(a,b,c)if"not_In_Guild"==b then g.mainData.legionData:quitLegion()return end if"otherOpen"==b then g.alertSuspend:showAlert(lang"legion_copy_box_other_open")else g.mainData.legionCopyData:addRewardChaptersById(c)local d=b local e=g.databaseManager.clanCopyRewardReader:getRewardById(d)local f=e.reward g.rewardManager:addRewardsByFixTb(f,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)end end
function sendGetYesterdayBoxReward(a,b,c)if not b then return end if not g.mainData.legionData:getGuildID()then g.tipsManager:showTextTips(lang"legion_have_quit_legion")return end local d,e=g.mainData.legionCopyData:checkCanGetLstRewardById(b,true)if d then if g.mainData.bagData:bagIsFullByBagID(g.bagConsts.DB_BAG_SPIRIT)then return end g.network:sendMsg(g.netConst.CS_LEGION_COPY_GET_LST_BOX_REWARD,function(c,d)a:onResponseLstBoxReward(c,b)end,{b,c})else if e then g.alertSuspend:showAlert(e)end end end
function onResponseLstBoxReward(a,b,c)if"not_In_Guild"==b then g.mainData.legionData:quitLegion()return end if"otherOpen"==b then g.alertSuspend:showAlert(lang"legion_copy_box_other_open")else g.mainData.legionCopyData:setLstRewardIsGetById(c)local d=b local e=g.databaseManager.clanCopyRewardReader:getRewardById(d)local f=e.reward g.rewardManager:addRewardsByFixTb(f,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)end end
function checkCanAttack(a,b,c,d)d=d or 1 local e=g.mainData.legionCopyData:getAttackNum()if e<=0 or d>e then g.alertSuspend:showAlert(lang"legion_copy_less_attack_times")return end local f=g.mainData.legionCopyData:getChapterStronghInfoById(b,c)if not f then return end local h=f.cur_hp if h<=0 then g.alertSuspend:showAlert(lang"legion_copy_have_defeated")return end local i=g.mainData.legionCopyData:getChapterInfoById(b)if not i then return end local j=i.atk_time if j then local k=g.databaseManager.clanReader:getFightCd()local l=g.timeManager:getServerTime()if l<j+k then local m=j+k-l g.alertSuspend:showAlert(lang"legion_copy_is_in_cdtime")return end end return true end
function sendAttack(a,b,c,d,e,f)if not c then return end d=d or 1 if not g.mainData.legionData:getGuildID()then g.tipsManager:showTextTips(lang"legion_have_quit_legion")return end if not a:checkCanAttack(b,c,d)then return end g.network:sendMsg(g.netConst.CS_LEGION_COPY_FIGHT,function(g,h)a:onResponseAttack(g,b,c,d,e,f)end,{b,c,d})end
function onResponseAttack(a,b,c,d,e,f,h)if type(b)~="table"and"not_In_Guild"~=b and"time"~=b then if h then h()end return end if"not_In_Guild"==b then g.mainData.legionData:quitLegion()return end if"time"==b then g.alertSuspend:showAlert(lang"legion_copy_is_in_cdtime")else if"killed"==b.ret then g.mainData.legionCopyData:handlerStrongHavePass(c,d,b.max_damage_name)g.alertSuspend:showAlert(lang"legion_copy_have_defeated")return end g.moduleManager.close(g.panelNameConst.legionCopyEnterFightPanel)local i=g.databaseManager.clanStronghReader:getStronghById(d)local j=false if f then local k=function(a)local b=0 local c=0 for d,e in pairs(a)do if g.priceTypeConst.COPPER==e[1]then b=b+e[3]elseif g.priceTypeConst.GUILD_CONTRIBUTION==e[1]then c=c+e[3]end end return b,c end local l={}local m=0 local n=0 DTO=require"game.struct.ListViewUnfixedHeightDto"for o=1,e do local p,q=k(i.base_reward)if o==e and b.is_kill then local r,s=k(i.kill_reward)p=p+r q=q+s end m=m+p n=n+q local t=DTO:new()t:setData{type=1,reward={copper=p,guild_contri=q}}t:setCellHeight(155)table.insert(l,t)end local u=DTO:new()u:setData{type=2,reward={copper=m,guild_contri=n,damage=b.damage}}u:setCellHeight(235)table.insert(l,u)a._sweep_data.list_data=l a._sweep_data.times=e if h then h()end else local v=b v.battle_bg=i.battle_bg v.strongh_id=d g.battleManager:creatFight(g.fightConst.COPY_LEGION,v)end g.mainData.legionCopyData:addHaveAttackTimes(e)g.mainData.legionCopyData:setAtkTimeById(c,g.timeManager:getServerTime())local w=i.base_reward for x=1,e do g.rewardManager:addRewardsByFixTb(w,false)end local y=b.is_kill if y then local z=i.kill_reward g.rewardManager:addRewardsByFixTb(z,false)end sendNotification(g.noteConst.NOTE_LEGION_COPY_UPDATE_ATTACK_TIMES)end end
function checkCanSweep(a,b,c)local d=g.mainData.legionCopyData:getChapterStronghInfoById(b,c)if not d then return end local e=d.cur_hp if e<=0 then g.alertSuspend:showAlert(lang"legion_copy_have_defeated")return end local f=g.mainData.legionCopyData:getChapterInfoById(b)if not f then return end local h=a:getCanBuyAttackTimes()local i=g.mainData.legionCopyData:getAttackNum()if i<=0 and h<=0 then g.alertSuspend:showAlert(lang"legion_copy_less_attack_times")return end return true end
function sendBuyAtkAndSweep(a,b,c,d)local e=a:getAttackNum()local f=function()local d=function()g.moduleManager.open(g.panelNameConst.legionStronghSweepPanel)end a._sweep_data={}a:sendAttack(b[1],b[2],c,true,d)g.moduleManager.close(g.panelNameConst.legionStronghSweepChooseNumPanel)end if c>e then a:sendBuyAttackTimes(c-e,d,f)else f()end end
function getSweepBuyNumTag(a)return a._sweep_buy_num_tag end
function setSweepBuyNumTag(a,b)a._sweep_buy_num_tag=b end
function getAttackNum(a)return g.mainData.legionCopyData:getAttackNum()end
function getSweepRewardData(a)return a._sweep_data end end)
_R("game/modules/legion/copy/LegionCopyRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)_item=nil _size=nil _data=nil
_B(_M,"dispose",1643)
function ctor(a)super.ctor(a)a:setTouchEnabled(false)end
_B(_M,"setData",3007)
function updateCell(a)
if a._item then
a._item:removeFromParentAndCleanup(true)
end
a._item=nil
a._item=g.priceIconFactory:createIconByTable(a._data,g.priceTypeConst.TYPE_5,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local b=CCSize(a._item:getSize().width,a._item:getSize().height)
local c=a.data[4]
if not a._lb_have_num then
a._lb_have_num=Label:create()
a._lb_have_num:setFontSize(18)
a._lb_have_num:setColor(ccc3(0xff,0xff,0xff))
a._lb_have_num:setAnchorPoint(CCPoint(0.5,0))
a._lb_have_num:setText(" ")
a._lb_have_num:setPosition(ccp(b.width*0.5,0))
a:addChild(a._lb_have_num)
end
if c then
a._lb_have_num:setText(c)
end
b.height=b.height+a._lb_have_num:getSize().height
a:setSize(b)
a._item:setPosition(ccp(0,a._lb_have_num:getSize().height))
a:addChild(a._item)
end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/legion/copy/LegionCopyRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCopyRewardCell=_RM"legion.copy.LegionCopyRewardCell"
_proxy=nil
_chapter_id=nil
function dispose(a)
a._proxy=nil
a._chapter_id=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
super.dispose(a)
end
_B(_M,"ctor",4026)
function dataReady(a)
if not a._chapter_id then
return
end
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_preview")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._panel:getUIByName("Label_title"):setText(lang("legion_reward_show"))
a._panel:getUIByName("Label_des1"):setText(lang("legion_copy_reward_tip1"))
a._panel:getUIByName("Label_des"):setText(lang("legion_copy_reward_tip2"))
a._list_view=a._panel:getUIByName("ListView_reward")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,LegionCopyRewardCell,130,10,4,100,25)
local b=a._proxy:getReviewRewardByChapter(a._chapter_id)
a._list_adapter:resetData(b)
end
_B(_M,"createEventTable",533)
function getName(a)return g.panelNameConst.legionCopyRewardPanel end end)
_R("game/modules/legion/copy/LegionCopyTargetCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
_proxy=nil
_chapter_id=nil
_select_state=nil
_can_attack=nil
_last_tip_str=nil
function dispose(a)
a._proxy=nil
a._chapter_id=nil
a._select_state=nil
a._can_attack=nil
a._last_tip_str=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a._panel=g.baseJsonUI:new("UI_clanCopy_copy_attackSet_cell")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_5")
b:setText(lang("legion_copy_check_reward"))
a._btn_icon=a._panel:getUIByName("Button_icon")
a._btn_icon:setScale(0.55)
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_force=a._panel:getUIByName("Label_fightnum")
a._btn_reset=a._panel:getUIByName("Button_reset")
a._btn_reset:setTitleText(lang("reset"))
a._btn_reset:enableTitleStroke(ccc3(0x9a,0x25,0x17),1,true)
end
function setData(a,b,c)
super.setData(a,b,c)
a._chapter_id=b
a:updateCell(b)
end
function updateCell(a,b)
a._chapter_id=b
if b then
local c=g.databaseManager.clanCopyReader:getChapterById(a._chapter_id)
local d=c["chapter"]
local e=c["name"]
a._lb_name:setText(string.format("%s %s",d,e))
local f=c["icon_little"]
local h=string.format("%s%s.png",g.resPathConst.GameImage,f)
a._btn_icon:loadTextures(h,h,h)
local i=c["copy_fightnum"]
local j=string.format("%s%s",lang("legion_copy_target_recommed_power"),i)
a._lb_force:setText(j)
local k=a._proxy:checkCanAttackByChapterId(a._chapter_id)
a._can_attack=k
if k then
g.util:shader(a._panel,0,true)
a._btn_reset:setTouchEnabled(true)
else
local l=c["preposition_copy_id"]
local m=g.databaseManager.clanCopyReader:getChapterById(l)
a._last_tip_str=string.format(lang("legion_copy_need_defeat_copy"),m["chapter"])
g.util:shader(a._panel,1,true)
a._btn_reset:setTouchEnabled(false)
end
end
end
_B(_M,"iconHandler",1720)
function resetHandler(a)
local b=g.databaseManager.clanCopyReader:getChapterById(a._chapter_id)
local c=b["chapter"]
local d=b["name"]
local e=string.format("%s%s",c,d)
local f=function()
a._proxy:sendResetCopy(a._chapter_id)
end
local h={
cancelCb=nil,
sureCb=f,
tip1=string.format("%s%s",lang("legion_reset_copy_tips"),e),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")
}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,h)
end
function createEventTable(a)
local b={}
b["Button_icon"]=function()a:iconHandler()end
b["Button_reset"]=function()a:resetHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_icon"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/legion/copy/LegionCopyTargetPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCopyTargetCell=_RM"legion.copy.LegionCopyTargetCell"
_proxy=nil
_list_adapter=nil
_chapters=nil
function dispose(a)
a._list_adapter:dispose()
a._list_adapter=nil
a._proxy=nil
a._chapters=nil
a:removeNoter()
a:removeBindable()
super.dispose(a)
end
_B(_M,"removeNoter",859)
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a.updateListView,a)end
function removeBindable(a)
g.mainData.legionCopyData:unbindSetter("_finished_max_id",a)
g.mainData.legionCopyData:unbindSetter("_reset_count",a)
end
function addBindable(a)
g.mainData.legionCopyData:bindSetter("_finished_max_id",a.updateListView,a)
g.mainData.legionCopyData:bindSetter("_reset_count",a.updateRest,a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a:initLayout()
a:updateListView()
a:addNoter()
a:addBindable()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_copy_attackSet")
a:addWidget(a._panel)
a._panel:getUIByName("Label_title"):setText(lang("legion_copy_target_title"))
a._panel:getUIByName("Label_des1"):setText(lang("legion_copy_target_tip_1"))
a._panel:getUIByName("Label_des2"):setText(lang("legion_copy_auto_reset_tip"))
a._list_view=a._panel:getUIByName("ListView_copy")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,LegionCopyTargetCell,130,5)
a._lb_reset=a._panel:getUIByName("Label_resetNum")
a:updateRest()
local b=g.mainData.legionData:getGuildMemberType()
local c=g.databaseManager.clanPrivilegeReader:canResetCopy(b)
local d=g.mainData.legionCopyData:getIsAutoReset()
a._btn_select=a._panel:getUIByName("CheckBox_reset")
local e=function(b,e)
if e==CHECKBOX_STATE_EVENT_SELECTED then
if not c then
a._btn_select:setSelectedState(d)
end
elseif e==CHECKBOX_STATE_EVENT_UNSELECTED then
if not c then
a._btn_select:setSelectedState(d)
end
end
end
a._btn_select:addEventListenerCheckBox(e)
a._btn_select:setSelectedState(d)
end
function updateListView(a)
a._chapters=a._proxy:getShowChapters()
if a._list_adapter then
a._list_adapter:resetData(a._chapters)
end
end
function updateRest(a)
local b=g.mainData.legionCopyData:getResetCount()
local c=g.databaseManager.clanReader:getMaxResetNumber()
local d=math.max(c-b,0)
local e=string.format("%s:%d",lang("legion_reset_times"),d)
a._lb_reset:setText(e)
end
function clickOutSideHandler(a)
local b=a._btn_select:getSelectedState()
a._proxy:sendAutoReset(b)
a:close()
end
function getName(a)return g.panelNameConst.legionCopyTargetPanel end end)
_R("game/modules/legion/copy/LegionStronghItem",function(...) module(...,_SU"BaseUI",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
_strongh_id=nil
_proxy=nil
_is_defeated=nil
_pic_scalex=nil
_pic_scaley=nil
function dispose(a)
a._strongh_id=nil
a._proxy=nil
a._is_defeated=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=LegionCopyProxy:ins()
a:initLayout()
a:playUpEffect()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_stronghItem")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
a._img_strongh=a._panel:getUIByName("Image_copy")
a._img_max_damage=a._panel:getUIByName("Image_15")
a._lb_max_damage=a._panel:getUIByName("Label_des")
a._img_defeat=a._panel:getUIByName("Image_defeat")
a._img_progress=a._panel:getUIByName("Image_bar_bg")
a._progress_hp=a._panel:getUIByName("ProgressBar_life")
a._img_country=a._panel:getUIByName("Image_country")
a._img_up=a._panel:getUIByName("Image_pointUp")
a._up_pos=ccp(167,40)
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_max_damage,ccc3(0,0,0))
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
a:playItemClickAction()
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_STRONGH_ITEM)
else
local d=false
if c==TOUCH_EVENT_ENDED then
a:stronghHandler()
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d then
a:playItemNormalAction()
end
end
end
a._img_strongh:addTouchEventListener(b)
end
function setStronghId(a,b)a._strongh_id=b a:updateLayout()end
function updateLayout(a)
if not a._strongh_id then
return
end
a._is_defeated=nil
local b=g.databaseManager.clanStronghReader:getStronghById(a._strongh_id)
local c=b["name"]
a._lb_name:setText(c)
local d=b["picture_id"]
local e=g.databaseManager.pictureOffsetReader:getPictureInfoById(d)
local f=e.url
a._img_strongh:loadTexture(f)
local h=a._img_strongh:getContentSize()
if e.flip==2 then
a._img_strongh:setFlipX(true)
else
a._img_strongh:setFlipX(false)
end
if(e.anchorOffset)then
local i=ccp(e.anchorOffset[1]/h.width,e.anchorOffset[2]/h.height)
a._img_strongh:setAnchorPoint(i)
end
a._pic_scalex=e.scaleX or 1
a._pic_scaley=e.scaleY or 1
a._img_strongh:setScaleX(a._pic_scalex)
a._img_strongh:setScaleY(a._pic_scaley)
local j=a._proxy:getCurOpenCopyId()
local k=g.mainData.legionCopyData:getChapterStronghInfoById(j,a._strongh_id)
local l=k["cur_hp"]
local m=k["max_hp"]
local n=k["damage_name"]
if l<=0 then
a._is_defeated=true
g.util:shader(a._img_strongh,1,true)
a._img_strongh:setTouchEnabled(false)
a._img_defeat:setVisible(true)
a._img_progress:setVisible(false)
a._img_max_damage:setVisible(true)
if n then
a._lb_max_damage:setText(string.format("%s",n))
else
a._lb_max_damage:setText("")
end
a._img_up:stopAllActions()
a._img_strongh:stopAllActions()
a._img_up:setPosition(a._up_pos)
else
g.util:shader(a._img_strongh,0,false)
a._img_strongh:setTouchEnabled(true)
a._img_defeat:setVisible(false)
a._img_progress:setVisible(true)
local o=l*100/m
a._progress_hp:setPercent(o)
a._lb_max_damage:setText("")
a._img_max_damage:setVisible(false)
a:playItemNormalAction()
end
local p=k["force"]
local q=string.format("%s%s.png",g.resPathConst.CountryIcon,a:getContryIcon(p))
a._img_country:loadTexture(q)
end
function playItemClickAction(a)
a._img_strongh:setScaleX(a._pic_scalex+0.05)
a._img_strongh:setScaleY(a._pic_scaley+0.05)
local b=1.06
local c=CCScaleBy:create(1.5,b,b)
local d=c:reverse()
a._img_strongh:stopAllActions()
a._img_strongh:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(c,d)))
end
function playItemNormalAction(a)
a._img_strongh:setScaleX(a._pic_scalex)
a._img_strongh:setScaleY(a._pic_scaley)
local b=1.03
local c=CCScaleBy:create(1.5,b,b)
local d=c:reverse()
a._img_strongh:stopAllActions()
a._img_strongh:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(c,d)))
end
_B(_M,"getContryIcon",4312)
function playUpEffect(a)
a._img_up:stopAllActions()
a._img_up:setPosition(a._up_pos)
local b=0.8
local c=10
local d=CCMoveBy:create(b,ccp(0,c))
local e=CCMoveBy:create(b,ccp(0,-c))
local f=CCArray:create()
f:addObject(d)
f:addObject(e)
a._img_up:runAction(CCRepeatForever:create(CCSequence:create(f)))
end
function stronghHandler(a)
g.moduleManager.open(g.panelNameConst.legionCopyEnterFightPanel,a._strongh_id)
end
function createTabEvent(a)
local b={}
b["Image_copy"]=function()a:stronghHandler()end
return b
end
_B(_M,"createTabSound",533,"createInstance",239) end)
_R("game/modules/legion/copy/LegionStronghPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
LegionStronghProxy=_RM"legion.copy.LegionStronghProxy"
LegionStronghItem=_RM"legion.copy.LegionStronghItem"
_proxy=nil
_chapter_id=nil
_all_strongh_items=nil
_cd_timer=nil
function dispose(a)
a._proxy=nil
a._chapter_id=nil
a:removeStronghItem()
a:removeNoter()
a:removeBindable()
a:removeAttackCdTimer()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_UPDATE_ATTACK_TIMES,a)
removeNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a)
removeNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_LEGION_COPY_UPDATE_ATTACK_TIMES,a.updateTimes,a)
regNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,a.receiveStronghInfo,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a.updateAllPanel,a)
regNotification(g.noteConst.NOTE_LEGION_COPY_RESET,a.receiveResetChapter,a)
end
_B(_M,"removeBindable",1091)
function addBindable(a)
g.mainData.legionCopyData:bindSetter("_reward_state_change",a.playBoxRewardTip,a)
end
function removeStronghItem(a)
if not a._all_strongh_items then
return
end
for b,c in pairs(a._all_strongh_items)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
a._all_strongh_items=nil
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=LegionCopyProxy:ins()
a._strongh_proxy=LegionStronghProxy:ins()
a._chapter_id=c
a._strongh_proxy:setChapterId(a._chapter_id)
local d=g.mainData.legionCopyData:getChapterInfoById(a._chapter_id)
local e=false
if d then
local f=g.mainData.legionCopyData:getCopyIsPassed(a._chapter_id)
if f then
local h=g.mainData.legionCopyData:getHpInfoById(a._chapter_id)
if h and h["cur_hp"]>0 then
e=true
end
else
e=true
end
else
e=true
end
if e then
a._strongh_proxy:checkDataAvialable(function()a:dataReady()end)
else
a:dataReady()
end
end
function dataReady(a)
if not a._chapter_id then
return
end
a:initLayout()
a:updateLayout()
a:addNoter()
a:addBindable()
a:panelReady()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_strongh")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=g.databaseManager.clanCopyReader:getChapterById(a._chapter_id)
local c=b["chapter"]
local d=b["name"]
local e=a._panel:getUIByName("Label_des")
e:setText(lang("legion_copy_chapter_pass_tip"))
local f=a._panel:getUIByName("Label_2")
f:setText(lang("legion_copy_need_reset_tip"))
local h=a._panel:getUIByName("Label_fightnum_des")
h:setText(lang("legion_copy_attack_times")..":")
a._img_win=a._panel:getUIByName("Image_des")
a._lb_attack_times=a._panel:getUIByName("Label_fightnum")
a._btn_tuji=a._panel:getUIByName("Button_addAll")
a._lb_hp=a._panel:getUIByName("Label_progress")
a._progress_hp=a._panel:getUIByName("ProgressBar_value")
a._img_box_tip=a._panel:getUIByName("Image_tips")
local i=a._panel:getUIByName("Image_icon")
i:loadTexture("clan_icon_destroy.png")
a._img_tip_pos=ccp(a._img_box_tip:getPosition())
g.util.addLabelStroke(h,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_attack_times,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_hp,ccc3(0,0,0))
local j=a._panel:getUIByName("Button_reward")
local function k(b,c)
if c==TOUCH_EVENT_BEGAN then
j:setScale(0.9)
g.util:shader(j,1,true,true)
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
else
local d=false
if c==TOUCH_EVENT_ENDED then
a:rewardHandler()
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d then
j:setScale(1)
g.util:shader(j,0,true)
end
end
end
j:addTouchEventListener(k)
a._lb_cd_des=a._panel:getUIByName("Label_cd_des")
a._lb_cd_des:setText(string.format("%s:",lang("legion_copy_attack_cd")))
a._lb_cd_time=a._panel:getUIByName("Label_cd")
end
function updateLayout(a)
a:initStronghItem()
a:updatePassLayer()
a:updateTimes()
a:updateHp()
a:playBoxRewardTip()
a:updateAttackTimer()
end
function initStronghItem(a)
a:removeStronghItem()
a._all_strongh_items={}
local b=a._proxy:getStronghPos()
local c=g.mainData.legionCopyData:getChapterStronghInfo(a._chapter_id)
local d=1
for e,f in pairs(c)do
local h=LegionStronghItem:new()
h:setStronghId(e)
local i=ccp(b[d][1],b[d][2])
h:setPosition(i)
a._panel:addChild(h)
a._all_strongh_items[e]=h
d=d+1
end
end
function updateAllPanel(a)
a:updateAllStronghItem()
a:updatePassLayer()
a:updateTimes()
a:updateHp()
a:playBoxRewardTip()
a:updateAttackTimer()
end
function updatePassLayer(a)
local b=g.mainData.legionCopyData:getCopyIsPassed(a._chapter_id)
if b then
a._img_win:setVisible(true)
else
a._img_win:setVisible(false)
end
end
function updateHp(a)
local b=g.mainData.legionCopyData:getCurHpByCopyId(a._chapter_id)
local c=g.mainData.legionCopyData:getMaxHpByCopyId(a._chapter_id)
local d=b*100/c
a._lb_hp:setText(string.format("%d%%",d))
a._progress_hp:setPercent(d)
end
function updateTimes(a)
local b=g.mainData.legionCopyData:getAttackNum()
a._lb_attack_times:setText(string.format("%d",b))
end
function updateAttackTimer(a)
local b=g.mainData.legionCopyData:getChapterInfoById(a._chapter_id)
if b then
local c=g.databaseManager.clanReader:getFightCd()
local d=g.timeManager:getServerTime()
local e=b["atk_time"]
local f=false
local h=0
if e and e>0 then
if e+c>d then
h=e+c-d
end
end
a:removeAttackCdTimer()
if h>0 then
a._lb_cd_time:setVisible(true)
a._lb_cd_des:setVisible(true)
local i=function()
h=h-1
local b=g.timeUtil:getTimeMinuteString(h,true)
a._lb_cd_time:setText(b)
end
local j=function()
a:removeAttackCdTimer()
end
a._attack_cd_timer=g.timerManager:addTimer(1,i,j,h)
local k=g.timeUtil:getTimeMinuteString(h,true)
a._lb_cd_time:setText(k)
end
end
end
function removeAttackCdTimer(a)
if a._attack_cd_timer then
g.timerManager:removeTimer(a._attack_cd_timer)
end
a._attack_cd_timer=nil
a._lb_cd_time:setVisible(false)
a._lb_cd_des:setVisible(false)
end
function playBoxRewardTip(a)
if not a._img_box_tip then
return
end
local b=a._proxy:getCurOpenCopyId()
a._img_box_tip:stopAllActions()
a._img_box_tip:setPosition(a._img_tip_pos)
local c=g.mainData.legionCopyData:checkCanGetBoxRewardById(b)
a._img_box_tip:setVisible(c)
if c then
local d=1
local e=15
local f=CCMoveBy:create(d,ccp(0,e))
local h=CCMoveBy:create(d,ccp(0,-e))
local i=CCArray:create()
i:addObject(f)
i:addObject(h)
a._img_box_tip:runAction(CCRepeatForever:create(CCSequence:create(i)))
end
end
function updateAllStronghItem(a)
if not a._all_strongh_items then
return
end
for b,c in pairs(a._all_strongh_items)do
c:updateLayout()
end
end
function updateStronghItem(a,b)
if not b then
return
end
if a._all_strongh_items[b]then
local c=a._all_strongh_items[b]
c:updateLayout()
end
end
function receiveStronghInfo(a,b)
local c=b["data"]
if not c then
return
end
local d=c["strongh_id"]
local e=c["copy_id"]
if a._chapter_id==e then
a:updateStronghItem(d)
a:updatePassLayer()
a:updateHp()
a:playBoxRewardTip()
end
end
function receiveResetChapter(a,b)
local c=b["data"]
if not c then
return
end
local d=c["copy_id"]
if d and d==a._chapter_id then
a:updateAllPanel()
end
end
function rewardHandler(a)
g.moduleManager.open(g.panelNameConst.legionCopyBoxPanel,a._chapter_id)
end
function addTimesHandler(a)
local b=a._proxy:getCanBuyAttackTimes()
if b>0 then
g.moduleManager.open(g.panelNameConst.legionCopyBuyAttackNumPanel,data)
else
local c,d=a._proxy:getNextVipAndTimes()
if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()or not c then
g.alertSuspend:showAlert(lang("buy_limit"))
return
end
local e=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local f={
cancelCb=nil,
sureCb=e,
tip1=lang("have_used_times"),
tip2=string.format(lang("to_vippanel_to_have_times"),c,d),
cancelBtnText=lang("to_think"),
sureBtnText=lang("to_charge")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,f)
end
end
function addAllHandler(a)
if a._proxy:checkCanTuji(true)then
g.moduleManager.open(g.panelNameConst.legionCopyAlertAllFightPanel)
end
end
function rankHandler(a)
local b={g.ranklistConst.LEGION_COPY,g.ranklistConst.LEGION_MEMBER_ATTACK}
g.moduleManager.open(g.panelNameConst.ranklistPanel,b)
end
_B(_M,"closeHandler",143)
function createEventTable(a)
local b={}
b["Button_addAll"]=function()a:addAllHandler()end
b["Button_back"]=function()a:closeHandler()end
b["Button_add"]=function()a:addTimesHandler()end
b["Button_rank"]=function()a:rankHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_add"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_rank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addAll"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backPanel(a)super.backPanel(a)a:updateAllPanel()end
function getName(a)return g.panelNameConst.legionStronghPanel end end)
_R("game/modules/legion/copy/LegionStronghProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionConst=_RC"LegionConst"
_ins=nil
_chapter_id=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_LEGION_COPY_STRONGINFO end
_B(_M,"_moduleRequestArgs",515,"essentialData",37)
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
g.mainData.legionCopyData:updateChapterData(b,a._chapter_id)
local c=g.mainData.legionCopyData:getHpInfoById(a._chapter_id)
if c and c["cur_hp"]==0 then
local d=g.mainData.legionCopyData:getCopyIsPassed(a._chapter_id)
if not d then
g.network:sendMsg(g.netConst.CS_LEGION_COPY_INFO,
function(a,b)
g.mainData.legionCopyData:parseData(a)
end,
{})
end
end
end
_B(_M,"setChapterId",551)
function getChapterId(a,b)return a._chapter_id end end)
_R("game/modules/legion/copy/sweep/LegionStronghSweepChooseNumPanel",function(...) module(...,_SU"baseSweep.BaseSweepChooseNumPanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
function clear(a)
a._args=nil
a:removeNoter()
super.clear(a)
end
_B(_M,"addNoter",2,"removeNoter",2)
function initData(a,b)
a._args=b
a._proxy=LegionCopyProxy:ins()
a._left_buy_num=a._proxy:getCanBuyAttackTimes()
a._attack_num=a._proxy:getAttackNum()
end
_B(_M,"getJsonName",27)
function initExtendUI(a)
a.costLab=a.panel:getUIByName("Label_cost")
a.checkBtn=a.panel:getUIByName("Button_check")
a.checkImg=a.panel:getUIByName("Image_check")
a.checkImg:setVisible(a._proxy:getSweepBuyNumTag())
end
function initPanelData(a)
local b=a._left_buy_num+a._attack_num
a.pageNavigator:regPageInfo(b,1)
local c
if a._attack_num~=0 then
c=a._attack_num
else
c=1
end
a:setChooseNum(c)
a.pageNavigator:setCurrentPage(c)
end
function setChooseNum(a,b)
a.numLab:setText(b)
a._all_num=b
local c=0
if b>a._attack_num then
c=b-a._attack_num
end
local d=0
local e=a._proxy:getHaveBuyTimes()
local f=e+1
local g=f+c-1
for h=f,g do
d=d+a._proxy:getCostBuyTimes(h)
end
a._all_cost=d
a.costLab:setText(a._all_cost)
if c>0 then
a.numLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.numLab:setColor(ccc3(0xff,0xff,0xff))
end
end
_B(_M,"createTabEvent",3089,"createTabSound",2589)
function checkHandler(a)
local b=a._proxy:getSweepBuyNumTag()
a.checkImg:setVisible(not b)
a._proxy:setSweepBuyNumTag(not b)
end
function confirmHandler(a)
if a._all_cost>g.mainData.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
local c=0
if a._all_num>a._attack_num then
c=a._all_num-a._attack_num
end
local d=a._proxy:getSweepBuyNumTag()
if not d and c>0 then
local e=function()
a._proxy:sendBuyAttackTimes(c,a._all_cost,function()
a._left_buy_num=a._proxy:getCanBuyAttackTimes()
a._attack_num=a._proxy:getAttackNum()
a:initPanelData()end)
end
local f={sureCb=e,tip1=string.format(lang("translate_1193"),a._all_cost),spendNum=a._all_cost}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)
else
a._proxy:sendBuyAtkAndSweep(a._args,a._all_num,a._all_cost)
end
end
end
function getName(a)return g.panelNameConst.legionStronghSweepChooseNumPanel end end)
_R("game/modules/legion/copy/sweep/LegionStronghSweepItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_sweepCell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_title=a._panel:getUIByName("Label_order")
a._lb_copper=a._panel:getUIByName("Label_copper")
a._lb_contri=a._panel:getUIByName("Label_arenaToken")
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b._data.reward
a._lb_title:setText(string.format(lang("shen_63"),c))
a._lb_copper:setText(a._data["copper"])
a._lb_contri:setText(a._data["guild_contri"])
end
function showMotion(a,b)
a._isShowMotion=b
if b then
AudioEngine.playEffectByID(425)
end
end end)
_R("game/modules/legion/copy/sweep/LegionStronghSweepItemTotal",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clanCopy_sweepTotal")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_copper=a._panel:getUIByName("Label_copper")
a._lb_contri=a._panel:getUIByName("Label_arenaToken")
a._lb_damage=a._panel:getUIByName("Label_jiangXingShi")
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b._data.reward
a._lb_copper:setText(a._data["copper"])
a._lb_contri:setText(a._data["guild_contri"])
a._lb_damage:setText(a._data["damage"])
end
function showMotion(a,b)
a._isShowMotion=b
if b then
AudioEngine.playEffectByID(428)
end
end end)
_R("game/modules/legion/copy/sweep/LegionStronghSweepPanel",function(...) module(...,_SU"BasePanel",_PS)ListViewUnfixedHeightAdapter=require"ui.listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"LegionStronghSweepItem=_RM"legion.copy.sweep.LegionStronghSweepItem"LegionStronghSweepItemTotal=_RM"legion.copy.sweep.LegionStronghSweepItemTotal"DiscoverSweepDto=_RM"discover.sweep.DiscoverSweepDto"TemplateItem=_RS"item.TemplateItem"TX_URL1="copy/saodangtubiaoTX"
function clear(a)a:clearTimer()g.assetManager:removeRes(TX_URL1)if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._proxy._sweep_data=nil a._panel=nil super.clear(a)end
function ctor(a,b,c)super.ctor(a,b)g.assetManager:loadRes(TX_URL1)a._proxy=LegionCopyProxy:ins()a._panel=nil a:initLayout()a:setBlackBg()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_clanCopy_sweepBg"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._btn_complete=a._panel:getUIByName"Button_confirm"a._btn_complete:enableTitleStroke(ccc3(0,0,0),1,true)a._isComplete=false a:initListView()a:recircleTimer()end
function initListView(a)a._list_adapter=ListViewUnfixedHeightAdapter:new()a._list_adapter:regUI(a._panel:getUIByName"ListView_main",nil,5,1)a._list_adapter:regCellCreater(a.createListViewCell,a)local b=a._proxy:getSweepRewardData()or{}a._list_data=b.list_data or{}a._length=#a._list_data a._dataLen=a._length if a._dataLen>2 then a._list_adapter:setDataAndJumpToPercent(a._list_data,100)else a._list_adapter:resetData(a._list_data)end a._isComplete=true a:setOutSideClose(true,true)end
function createListViewCell(a,b,c)local d=c._data.type local e=LegionStronghSweepItem if d==2 then e=LegionStronghSweepItemTotal end local f=a._list_adapter:getCellByCellTypeFromPool("LegionStronghSweepCell_"..d)if f~=nil then a:checkCellMotion(b,f)return f end f=e:new()f:setCellType("LegionStronghSweepCell_"..d)a:checkCellMotion(b,f)return f end
_B(_M,"recircleTimer",142)
function addData(a)local b={}a._dataLen=a._dataLen+1 for c=1,a._dataLen do b[c]=a._list_data[c]end if a._dataLen>2 then a._list_adapter:setDataAndJumpToPercent(b,100)else a._list_adapter:resetData(b)end a:recircleTimer()end
_B(_M,"checkCellMotion",948,"showFinished",229,"completeHandler",143)
function createTabEvent(a)local b={}b.Button_confirm=function()a:completeHandler()end return b end
_B(_M,"createTabSound",1820)
function getName(a)return g.panelNameConst.legionStronghSweepPanel end
if not _patchedRecheck5LegionSweepV1 then _patchedRecheck5LegionSweepV1=true function clearTimer(a)if a._timerId~=nil and a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)a._timerId=-1 end end end end)
_R("game/modules/legion/info/LegionApplyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionMemberProxy=_RM"legion.info.LegionMemberProxy"
_panel=nil
_proxy=nil
_B(_M,"dispose",3150,"clearData",3977)
function ctor(a)
super.ctor(a)
a._proxy=LegionMemberProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_memberapply")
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
_B(_M,"setData",3762)
function updateCell(a,b)
a._data=b
if b then
local c=a._data["uname"]or""
a._lb_name:setText(c)
local d=a._data["level"]or 0
a._lb_level:setText(tostring(d))
local e=a._data["fight_force"]or 0
a._lb_ability:setText(tostring(e))
end
end
function setUserHead(a)
local b=a._data.uid
local c=a._data.utid
if a and b and c then
local d=a._data["quality"]
a._note_head_icon=string.format("%s_%s_%s",
g.noteConst.NOTE_LEGION_MEMBER_ICON,b,c)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a,d)
end
local e=a._data["dress_id"]
local f=g.userHeadManager:getUserHead(b,nil,100,100,c,a._note_head_icon,d,e)
a:addUserHead(f)
local h=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(h,100)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",4981,"setSelected",2,"cancelSelected",2)
function acceptHandler(a)a._proxy:doAgreeApply(a._data.uid)end
function refuseHandler(a)a._proxy:dorefuseApply(a._data.uid)end
_B(_M,"createEventTable",4182,"createTabSound",3335) end)
_R("game/modules/legion/info/LegionAppointPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionMemberProxy=_RM"legion.info.LegionMemberProxy"
LegionPositionCell=_RM"legion.info.LegionPositionCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionConst=_RC"LegionConst"
_proxy=nil
_B(_M,"dispose",1652)
function removeNoter(a)removeNotification(LegionConst.LEGION_APPOINT_NOTE,a)end
function addNoter(a)regNotification(LegionConst.LEGION_APPOINT_NOTE,a.getAppointNote,a)end
function ctor(a,b,...)
super.ctor(a)
local c={...}
a._data=type(c[1])=="table"and c[1]or{}
a._proxy=LegionMemberProxy:ins()
a:addNoter()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_appoint")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_appoint")
b:setText(lang("legion_appoint"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a._listview=a._panel:getUIByName("ListView_appointlist")
a._listview:setTouchEnabled(true)
local c={}
table.insert(c,LegionConst.LEADER)
table.insert(c,LegionConst.VICE_LEADER)
table.insert(c,LegionConst.ELDERS)
table.insert(c,LegionConst.ORDINARY_MEMBER)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,LegionPositionCell,50,30,1,240,0)
a._list_adapter:resetData(c)
end
function appoint(a,b)
if LegionConst.LEADER==b then
a._proxy:resetLeader(b,a._data)
else
a._proxy:appointMemberType(b,a._data)
end
end
_B(_M,"getAppointNote",1515,"createEventTable",533,"closeHandler",143)
function getName(a)return g.panelNameConst.legionAppointPanel end end)
_R("game/modules/legion/info/LegionCheckMemberPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionMemberProxy=_RM"legion.info.LegionMemberProxy"
LegionConst=_RC"LegionConst"
HeadIcon=_RU"headIcon.headIcon"
_proxy=nil
_data=nil
_B(_M,"dispose",976,"clearData",170)
function ctor(a,b,...)
super.ctor(a)
local c={...}
a._data=type(c[1])=="table"and c[1]or{}
a._proxy=LegionMemberProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_membeinfo")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_memberinfoname")
b:setText(lang("legion_member_info"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
local c=a._panel:getUIByName("Label_level_name")
c:setText(lang("level")..":")
local d=a._panel:getUIByName("Label_zhanli")
d:setText(lang("fight_force")..":")
local e=a._data["uname"]or" "
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_name:setText(e)
a._img_icon_bg=a._panel:getUIByName("Image_head")
local f=a._data["fight_force"]or 0
a._lb_ablity=a._panel:getUIByName("Label_ability")
a._lb_ablity:setText(tostring(f))
if d and a._lb_ablity and d.getPositionX and d.getContentSize then
local zRight=d:getPositionX()+(1-(d.getAnchorPoint and d:getAnchorPoint().x or 0.5))*d:getContentSize().width+8
local aLeft=a._lb_ablity:getPositionX()-(a._lb_ablity.getAnchorPoint and a._lb_ablity:getAnchorPoint().x or 0)*a._lb_ablity:getContentSize().width
if aLeft<zRight then a._lb_ablity:setPositionX(a._lb_ablity:getPositionX()+(zRight-aLeft))end
end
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
a._btn_chat=a._panel:getUIByName("Button_talk")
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
function setUserHead(a)
local b=a._data.uid
local c=a._data.utid
if a and b and c then
local d=a._data["quality"]or 4
local e=a._data["dress_id"]
local f=a._data.avatar_id or 0
local g=a._data.title_id
a._img_icon=HeadIcon:new()
local h={
utid=c,
size=100,
quality=d,
fashionId=e,
frameId=f,
title_id=g,
}
a._img_icon:setData(h)
a._img_icon_bg:addChild(a._img_icon)
end
end
_B(_M,"removeUserHead",2231,"updateViewByInfo",36,"friendHandler",1798,"chatHandler",4435,"appointHandler",788,"checkFormationHandler",790,"fightHandler",791,"flowersHandler",2,"createEventTable",6424,"createTabSound",5612)
function getName(a)return g.panelNameConst.legionCheckMemberPanel end end)
_R("game/modules/legion/info/LegionMemberCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionMemberProxy=_RM"legion.info.LegionMemberProxy"
LegionConst=_RC"LegionConst"
_panel=nil
_proxy=nil
_B(_M,"dispose",3786,"clearData",3977)
function removeNoter(a)removeNotification(g.noteConst.NOTE_LEGION_LEADER_UPDATE,a)end
function ctor(a)
super.ctor(a)
a._proxy=LegionMemberProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_member")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
local b=a._panel:getUIByName("Label_10")
local c=a._panel:getUIByName("Label_12")
a._lb_contri_1=a._panel:getUIByName("Label_9")
a._lb_contri_2=a._panel:getUIByName("Label_building")
a._lb_contri_cost=a._panel:getUIByName("Label_bulid")
a._lb_level=a._panel:getUIByName("Label_level")
a._lb_name=a._panel:getUIByName("Label_name")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
a._lb_ability=a._panel:getUIByName("Label_ability")
a._lb_contri=a._panel:getUIByName("Label_contribution")
a._lb_build=a._panel:getUIByName("Label_bulid")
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
function addNoter(a)regNotification(g.noteConst.NOTE_LEGION_LEADER_UPDATE,a.updateCell,a)end
function getCostStrByContributeType(a,b)
local c=nil
if b then
local d=g.databaseManager.clanReader:getBuildCostByType(b)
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
function updateCell(a)
a:setAllBtnNotEnabled()
if not a._data then
return
end
local b=a._data["uname"]or" "
a._lb_name:setText(b)
local c=a._data["level"]or" "
a._lb_level:setText(tostring(c))
local d=a._data["fight_force"]or 0
a._lb_ability:setText(tostring(d))
local e=a._data["contri_total"]or 0
a._lb_contri:setText(tostring(e))
local f=a._data["guild_point_total"]or 0
a._lb_his_contri:setText(f)
local h=a._data["contri_type"]or 0
local i=a:getCostStrByContributeType(h)
local j=41
local k=340
if i then
local l=string.format("（%s",lang("legion_have_buildnum"))
a._lb_contri_1:setText(l)
a._lb_contri_cost:setText(i)
local m=string.format("%s）",lang("legion_build"))
a._lb_contri_2:setText(m)
a._lb_contri_1:setPosition(ccp(k,j))
local n,o=a._lb_contri_1:getPosition()
local p=a._lb_contri_1:getContentSize()
a._lb_contri_cost:setPosition(ccp(n+p.width,o))
n,o=a._lb_contri_cost:getPosition()
p=a._lb_contri_cost:getContentSize()
a._lb_contri_2:setPosition(ccp(n+p.width,o))
else
a._lb_contri_1:setPosition(ccp(k,j))
local q=string.format("（%s）",lang("legon_no_contribute"))
a._lb_contri_1:setText(q)
a._lb_contri_cost:setText(" ")
a._lb_contri_2:setText(" ")
end
local r=tonumber(a._data["status"]or 0)
local s=" "
if LegionConst.ON_LINE==r then
s=lang("legion_online")
a._lb_line:setColor(ccc3(30,249,82))
elseif LegionConst.OFF_LINE==r then
local t=a._data["logoff_time"]
local u=g.timeManager:getServerTime()
s=g.timeUtil:getFormatPassTime(u-t)
a._lb_line:setColor(ccc3(0xbe,0xbe,0xbe))
end
a._lb_line:setText(s)
local v=a._data["member_type"]
local w=g.databaseManager.clanPrivilegeReader:getInfoByPost(v)
local x={}
x[LegionConst.LEADER]=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_juexingjin")
x[LegionConst.VICE_LEADER]=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_juexingyin")
if LegionConst.LEADER==tonumber(v)or LegionConst.VICE_LEADER==tonumber(v)then
local y=x[tonumber(v)]
a._img_gold_icon:loadTexture(y)
a._img_gold_icon:setVisible(true)
else
a._img_gold_icon:setVisible(false)
end
local z=w["position_icon"]
if z then
local A=string.format("%s%s",g.resPathConst.GameImage,z)
a._img_post_position:loadTexture(A)
end
local B=false
local C=a._data["uid"]
local D=ccp(680,70)
local E=ccp(680,95)
local F=ccp(680,40)
if g.mainData.userdata.uid==C then
B=true
a._btn_quit:setTouchEnabled(true)
a._btn_quit:setVisible(true)
a._btn_quit:setPosition(D)
end
local G=g.mainData.legionData:getGuildMemberType()
if not B then
if LegionConst.LEADER==tonumber(v)then
a._btn_check:setTouchEnabled(true)
a._btn_check:setVisible(true)
a._btn_check:setPosition(E)
a._btn_impeach:setTouchEnabled(true)
a._btn_impeach:setVisible(true)
a._btn_impeach:setPosition(F)
else
local H=g.databaseManager.clanPrivilegeReader:canSubmember(G)
if H then
a._btn_check:setTouchEnabled(true)
a._btn_check:setVisible(true)
a._btn_check:setPosition(E)
a._btn_remove:setTouchEnabled(true)
a._btn_remove:setVisible(true)
a._btn_remove:setPosition(F)
else
a._btn_check:setTouchEnabled(true)
a._btn_check:setVisible(true)
a._btn_check:setPosition(D)
end
end
end
end
_B(_M,"setAllBtnNotEnabled",5918)
function setUserHead(a)
local b=a._data.uid
local c=a._data.utid
if a and b and c then
a._note_head_icon=string.format("%s_%s_%s",
g.noteConst.NOTE_LEGION_MEMBER_ICON,b,c)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
local d=a._data["quality"]
local e=a._data["dress_id"]
local f=g.userHeadManager:getUserHead(b,nil,100,100,c,a._note_head_icon,d,e)
a:addUserHead(f)
local h=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(h,100)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
_B(_M,"addHeadHandler",941,"addUserHead",5331,"removeUserHead",4981,"setSelected",2,"cancelSelected",2,"checkHandler",789,"impeachmentHandler",521)
function quitHandler(a)
local b=function()a._proxy:doQuit(a._data)end
local c={
cancelCb=nil,
sureCb=b,
tip1=lang("legion_user_quit_legion"),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,c)
end
function removeHandler(a)
local b=function()a._proxy:doRemove(a._data.uid)end
local c={
cancelCb=nil,
sureCb=b,
tip1=string.format(lang("legion_remove_member_tip"),a._data["uname"]),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,c)
end
_B(_M,"createEventTable",5892,"createTabSound",5105) end)
_R("game/modules/legion/info/LegionMemberPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionMemberProxy=_RM"legion.info.LegionMemberProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionMemberCell=_RM"legion.info.LegionMemberCell"
LegionApplyCell=_RM"legion.info.LegionApplyCell"
TabButtonList=_RU"TabButtonList"
LegionConst=_RC"LegionConst"
_proxy=nil
_cur_type=nil
_member_type="member"
_apply_type="apply"
_member_list=nil
_apply_list=nil
_member_send_server=nil
_apply_send_server=nil
_B(_M,"dispose",6141)
function removeNoter(a)
removeNotification(g.netConst.CS_LEGION_GETMEMBERLIST,a)
removeNotification(g.netConst.CS_LEGION_GETAPPLYLIST,a)
removeNotification(g.netConst.CS_LEGION_KICKMEMBER,a)
removeNotification(g.netConst.CS_LEGION_AGREEAPPLY,a)
removeNotification(g.netConst.CS_LEGION_REFUSEAPPLY,a)
removeNotification(g.netConst.CS_LEGION_SET_MEMBERTYPE,a)
removeNotification(g.noteConst.NOTE_LEGION_MEMBER_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_CLEAR_APPLY,a)
removeNotification(g.noteConst.NOTE_LEGION_IMPEACH,a)
end
function addNoter(a)
regNotification(g.netConst.CS_LEGION_GETMEMBERLIST,a.updateList,a)
regNotification(g.netConst.CS_LEGION_GETAPPLYLIST,a.updateList,a)
regNotification(g.netConst.CS_LEGION_KICKMEMBER,a.removeMemberList,a)
regNotification(g.netConst.CS_LEGION_AGREEAPPLY,a.agreeApplyList,a)
regNotification(g.netConst.CS_LEGION_REFUSEAPPLY,a.refuseApplyList,a)
regNotification(g.netConst.CS_LEGION_SET_MEMBERTYPE,a.updateMemberType,a)
regNotification(g.noteConst.NOTE_LEGION_MEMBER_RED,a.updateRedState,a)
regNotification(g.noteConst.NOTE_LEGION_CLEAR_APPLY,a.clearApplyList,a)
regNotification(g.noteConst.NOTE_LEGION_IMPEACH,a.updateImpeach,a)
end
function ctor(a)
super.ctor(a)
a._member_send_server={}
a._member_send_server[0]=true
a._apply_send_server={}
a._cur_type=a._member_type
a._proxy=LegionMemberProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",2521)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_memberlist")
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
local b=g.databaseManager.clanReader:getImpeachLimit()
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
function updateList(a)
local b={}
if a._list_adapter then
a._list_adapter:dispose()
a._list_adapter=nil
end
if a._listview then
a._listview:removeAllItems()
end
a._list_adapter=ListViewWithBaseCellAdapter:new()
if a._member_type==a._cur_type then
a._member_list=a._proxy:getMemberList()
b=a._member_list
a._list_adapter:regUI(a._listview,LegionMemberCell,138,5,1,780,0)
elseif a._apply_type==a._cur_type then
a._apply_list=a._proxy:getApplyList()
b=a._apply_list
a._list_adapter:regUI(a._listview,LegionApplyCell,138,5,1,780,0)
end
a._list_adapter:resetData(b)
a:updateTypeLayer()
a:updateImpeach()
end
function updateTypeLayer(a)
local b=""
local c=""
local d=""
local e=g.mainData.legionMemberData:getAllMemberNum()
local f=g.mainData.legionMemberData:getAllApplyNum()
local h=g.mainData.legionMemberData:getMemberOnlineNum()
local i=g.mainData.legionData:getMemberLimit()
if a._member_type==a._cur_type then
a._btn_refuse:setVisible(false)
b=lang("legion_online_number")..":"
c=string.format("%s/",h)
d=tostring(e)
elseif a._apply_type==a._cur_type then
b=lang("legion_all_number")..":"
c=string.format("%s/",e)
d=tostring(i)
if f>0 then
a._btn_refuse:setVisible(true)
else
a._btn_refuse:setVisible(false)
end
end
a._lb_num_name:setText(b)
a._lb_onlin_num:setText(c)
a._lb_num_limit:setText(d)
end
function updateImpeach(a)
local b=g.mainData.legionData:getImpeachNumber()
local c=false
if b>0 then
c=true
end
a._lb_impeach:setVisible(c)
a._lb_impeach_limit:setVisible(c)
a._lb_impeach_name:setVisible(c)
a._lb_impeach:setText(tostring(b))
end
function scrollingEvent(a,b,c)
local d=a._listview:getScrollToPercentVertical()or 0
if a._member_type==a._cur_type then
local e=a._proxy:getMemberOffSet()
local f=a._member_send_server[e]
if d and d>=LegionConst.NEXT_PAGE_SERVER_PERCENT and not f then
a._member_send_server[e]=true
a._proxy:newPageMember()
end
elseif a._apply_type==a._cur_type then
local g=a._proxy:getApplyOffSet()
local h=a._apply_send_server[g]
if d and d>=LegionConst.NEXT_PAGE_SERVER_PERCENT and not h then
a._apply_send_server[g]=true
a._proxy:doApplyList()
end
end
end
_B(_M,"removeMemberList",4631,"agreeApplyList",5324,"refuseApplyList",4630,"clearApplyList",3872,"updateMemberType",6548)
function updateRedState(a)
local b=g.mainData.legionMemberData:checkHasApply()
a._img_apply_red:setVisible(b)
end
_B(_M,"memberHandler",2728,"applyHandler",4347,"refuseHandler",522,"createEventTable",2633,"createTabSound",1964)
function getName(a)return g.panelNameConst.legionMemberPanel end end)
_R("game/modules/legion/info/LegionMemberProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionConst=_RC"LegionConst"
network=require("system.Network")
_removeIndex=nil
_member_offSet=0
_apply_Offset=0
_all_member_num=nil
_cur_server_member_num=nil
_all_apply_num=nil
PGGE_REQUEST_NUM=g.databaseManager.clanReader:getMaxClanMember()
_B(_M,"ins",951,"cotr",223,"_moduleRequestMethodName",316,"essentialData",680,"_moduleRequestArgs",516)
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
else
g.mainData.legionMemberData:resetData()
g.mainData.legionMemberData:updateMemberList(b.data)
g.mainData.legionMemberData:setAllMemberNum(b.count)
a._apply_Offset=0
a._all_apply_num=nil
a._all_member_num=tonumber(b.count)
a._member_offSet=tonumber(b.offset)+PGGE_REQUEST_NUM
a._cur_server_member_num=0
end
end
function newPageMember(a)
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a._member_offSet<a._all_member_num then
g.network:sendMsg(g.netConst.CS_LEGION_GETMEMBERLIST,
function(b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
a:newPageMemberParse(b)
end,
{a._member_offSet,PGGE_REQUEST_NUM})
end
end
function newPageMemberParse(a,b)
g.mainData.legionMemberData:updateMemberList(b.data)
g.mainData.legionMemberData:setAllMemberNum(b.count)
a._all_member_num=tonumber(b.count)
a._member_offSet=tonumber(b.offset)+PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_GETMEMBERLIST)
end
function doApplyList(a)
if not g.mainData.legionData:getGuildID()then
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
g.network:sendMsg(g.netConst.CS_LEGION_GETAPPLYLIST,
function(b,c)
a:applyListResponse(b,c)
end,
{a._apply_Offset,PGGE_REQUEST_NUM})
end
end
function applyListResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
g.mainData.legionMemberData:updateApplyList(b.data)
g.mainData.legionMemberData:setAllApplyNum(b.count)
a._all_apply_num=tonumber(b.count)
a._apply_Offset=tonumber(b.offset)+PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_GETAPPLYLIST)
end
function getMemberList(a)return g.mainData.legionMemberData:getMemberList()end
function getApplyList(a)return g.mainData.legionMemberData:getApplyList()end
_B(_M,"getRemoveIndex",67,"getMemberOffSet",62,"getApplyOffSet",42)
function doCheck(a,b)
if b then
g.moduleManager.open(g.panelNameConst.legionCheckMemberPanel,b)
end
end
function doImpeachment(a)
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_IMPEACH,
function(a,b)
if"not_In_Guild"==a then
g.mainData.legionData:quitLegion()
elseif"ok"==a then
g.mainData.legionData:addImpeachNum(1)
g.alertSuspend:showAlert(lang("legion_impeachment_tips"))
sendNotification(g.noteConst.NOTE_LEGION_IMPEACH)
elseif"impeachSelf"==a then
g.alertSuspend:showAlert(lang("legion_cannot_impeach_self"))
elseif"haveImpeached"==a then
g.alertSuspend:showAlert(lang("legion_have_impeached"))
elseif"timeNotArrive"==a then
g.alertSuspend:showAlert(lang("legion_cannot_impeach"))
end
end)
end
function doQuit(a)
if not g.mainData.legionData:getGuildID()then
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
local b=g.mainData.legionData:getGuildMemberType()
local c=g.netConst.CS_LEGION_QUIT
if LegionConst.LEADER==b then
if a._all_member_num>1 then
g.alertSuspend:showAlert(lang("legion_leader_quit_tips"))
return
end
c=g.netConst.CS_LEGION_DISMISS
end
g.network:sendMsg(c,function(b,c)
a:quitResponse(b,c)
end)
end
function quitResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
elseif"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_quit_while_battle"))
return
elseif"ok"==b then
local d=g.timeManager:getServerTime()
local e=g.databaseManager.clanReader:getCD()
local f=d+tonumber(e)
g.mainData.legionData:setGuildJoinCD(f)
g.mainData.legionData:quitLegion()
end
end
function doRemove(a,b)
if not g.mainData.legionData:getGuildID()then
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
local c=g.databaseManager.clanReader:getMaxRemoveMember()
local d=g.mainData.legionData:getGuildRemoveNumber()
if d and d>=c then
g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return
end
g.network:sendMsg(g.netConst.CS_LEGION_KICKMEMBER,
function(b,c)
a:doRemoveResponse(b,c)
end,
{b})
end
function doRemoveResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
if"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_remove_while_battle"))
return
end
if"kick_num_limit"==b then
local d=g.databaseManager.clanReader:getMaxRemoveMember()
g.mainData.legionData:setGuildRemoveNumber(d)
g.alertSuspend:showAlert(lang("legion_remove_member_max_tip"))
return
end
if"ok"==b or"other_not_In_Guild"==b then
if"ok"==b then
g.mainData.legionData:addGuildRemoveNumber(1)
end
local e=c[1]
a:handleRemoveMember(e)
end
end
function checkCanAgreeApply(a)
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a:checkIsBattleTime()then
g.alertSuspend:showAlert(lang("legion_cannot_add_while_battle"))
return
end
local b=g.mainData.legionData:getGuildMemberType()
local c=g.databaseManager.clanPrivilegeReader:canAddmember(b)
if c then
return true
else
g.alertSuspend:showAlert(lang("legion_agree_apply_tips"))
return
end
end
function doAgreeApply(a,b)
if a:checkCanAgreeApply()then
g.network:sendMsg(g.netConst.CS_LEGION_AGREEAPPLY,
function(b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
a:agreeApplyResponse(b,c)
end,
{b})
end
end
function agreeApplyResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
local d=c[1]
local e=true
if"userHaveJoined"==b then
local f=g.mainData.legionMemberData:removeApplyList(d)
a._removeIndex=f
g.alertSuspend:showAlert(lang("legion_user_have_legion"))
elseif"exceed"==b then
g.alertSuspend:showAlert(lang("legion_member_limit"))
elseif"guildWarTime"==b then
e=false
g.alertSuspend:showAlert(lang("legion_cannot_add_while_battle"))
elseif"ok"==b then
local h=g.mainData.legionMemberData:addMemberList(d)
a._all_member_num=a._all_member_num+1
a._removeIndex=h
end
if e then
a._all_apply_num=a._all_apply_num-1
sendNotification(g.netConst.CS_LEGION_AGREEAPPLY)
end
end
function checkCanRefuseApply(a)
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
local b=g.mainData.legionData:getGuildMemberType()
local c=g.databaseManager.clanPrivilegeReader:refuseMember(b)
if c then
return true
else
g.alertSuspend:showAlert(lang("legion_refuse_apply_tips"))
return
end
end
function dorefuseApply(a,b)
if a:checkCanRefuseApply()and b then
g.network:sendMsg(g.netConst.CS_LEGION_REFUSEAPPLY,
function(b,c)
a:refuseApplyResponse(b,c)
end,
{b})
end
end
function refuseApplyResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
local d=c[1]
local e=g.mainData.legionMemberData:removeApplyList(d)
a._all_apply_num=a._all_apply_num-1
a._removeIndex=e
sendNotification(g.netConst.CS_LEGION_REFUSEAPPLY)
end
function dorefuseAllApply(a)
if a:checkCanRefuseApply()then
g.network:sendMsg(g.netConst.CS_LEGION_REFUSEALLAPPLY,
function(b,c)
a:refuseAllApplyResponse(b,c)
end,
{})
end
end
function refuseAllApplyResponse(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
elseif"ok"==b then
a._apply_Offset=0
g.mainData.legionMemberData:clearApplyList()
sendNotification(g.noteConst.NOTE_LEGION_CLEAR_APPLY)
elseif"failed"==b then
g.mainData.legionMemberData:clearApplyList()
a._apply_Offset=0
a:doApplyList()
end
end
function getAppointPrivilege(a,b,c)
if b and c then
local d=false
local e=function(a)
if LegionConst.LEADER==a then
return LegionConst.LEADER
end
end
local f=function(a)
if g.databaseManager.clanPrivilegeReader:canAppointViceLeader(a)then
return LegionConst.VICE_LEADER
end
end
local h=function(a)
if g.databaseManager.clanPrivilegeReader:canAppointElders(a)then
return LegionConst.ELDERS
end
end
local i=function(a)
if g.databaseManager.clanPrivilegeReader:canAppointMember(a)then
return LegionConst.ORDINARY_MEMBER
end
end
local j={e(b),f(b),h(b),i(b)}
for k,l in pairs(j)do
if l and c==l then
d=true
end
end
return d
end
end
function addFriend(a,b)
if b then
local c=require("game.modules.friend.EnFriendProxy"):ins()
c:requestFriend(b)
end
end
function appointPanel(a,b)
local c=g.mainData.legionData:getGuildMemberType()
local d=b["member_type"]
local e=a:getAppointPrivilege(c,d)
if e then
g.moduleManager.open(g.panelNameConst.legionAppointPanel,b)
else
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
end
function doFight(a,b,c,d)
local e=require("game.modules.friend.EnFriendProxy"):ins()
local f=g.mainData.userdata.uid
local h=b.uid
e:testAtk(f,h,b)
end
function doCheckFormation(a,b)
FormationProxy=require("game.modules.formation.FormationProxy")
FormationProxy:ins():sendGetOtherPositionInfo(b["uid"])
end
function checkCanApoint(a,b,c)
if not g.mainData.legionData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a:checkIsBattleTime()then
g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))
return
end
if a:checkIsCrossBattleTime()then
if c.member_type==LegionConst.VICE_LEADER then
g.alertSuspend:showAlert(lang("translate_1556"))
return
end
end
local d=g.mainData.legionData:getGuildMemberType()
local e=tonumber(c.member_type or 0)
if e==b then
g.alertSuspend:showAlert(lang("legion_the_same_post"))
return
end
if LegionConst.LEADER==b then
if LegionConst.LEADER==d then
if a:checkIsCrossBattleTime()then
g.alertSuspend:showAlert(lang("translate_1557"))
return
end
return true
else
g.alertSuspend:showAlert(lang("legion_reset_leader_tips"))
return
end
elseif LegionConst.VICE_LEADER==b then
local f=g.databaseManager.clanPrivilegeReader:canAppointViceLeader(d)
if f then
return true
else
g.alertSuspend:showAlert(lang("legion_appoint_vice_leader_tips"))
return
end
elseif LegionConst.ELDERS==b then
local h=g.databaseManager.clanPrivilegeReader:canAppointElders(d)
if h then
return true
else
g.alertSuspend:showAlert(lang("legion_appoint_elders_tips"))
return
end
elseif LegionConst.ORDINARY_MEMBER==b then
local i=g.databaseManager.clanPrivilegeReader:canAppointViceLeader(d)
if i then
return true
else
g.alertSuspend:showAlert(lang("legion_demote_member_tips"))
return
end
end
end
function resetLeader(a,b,c)
if b and c then
if not a:checkCanApoint(b,c)then
return
end
if c and c.uid then
g.network:sendMsg(g.netConst.CS_LEGION_TRANSPRESIDENT,
function(b,d)
a:resetLeaderResponse(b,c)
end,
{c.uid})
end
end
end
function resetLeaderResponse(a,b,c)
local d=c.uid
local e=false
if"ok"==b then
e=true
elseif"other_not_In_Guild"==b then
a:handleRemoveMember(d)
elseif"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))
end
if e then
local f=string.format("%s%s",lang("legion_reset_leader"),lang("success"))
g.alertSuspend:showAlert(f)
local h=g.mainData.legionMemberData:resetLeader(d)
g.moduleManager.close(g.panelNameConst.legionAppointPanel)
g.moduleManager.close(g.panelNameConst.legionCheckMemberPanel)
sendNotification(g.noteConst.NOTE_LEGION_LEADER_UPDATE)
end
end
function appointMemberType(a,b,c)
if c and c.uid and b then
local d=c.uid
if not a:checkCanApoint(b,c)then
return
end
g.network:sendMsg(g.netConst.CS_LEGION_SET_MEMBERTYPE,
function(d,e)
a:appointResponse(d,c,b)
end,
{d,b})
end
end
function appointResponse(a,b,c,d)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
return
end
local e=true
local f={}
local h=c.uid
if"ok"==b then
f=g.mainData.legionMemberData:appointMemberType(d,h)
elseif"type_same"==b then
f=g.mainData.legionMemberData:appointMemberType(d,h)
elseif"type_max"==b then
g.alertSuspend:showAlert(lang("legion_member_type_is_max"))
e=false
elseif"other_not_In_Guild"==b then
g.alertSuspend:showAlert(lang("legion_user_exit_legion"))
a:handleRemoveMember(h)
e=false
elseif"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))
e=false
end
if e then
g.alertSuspend:showAlert(lang("legion_appoint_success"))
g.moduleManager.close(g.panelNameConst.legionAppointPanel)
g.moduleManager.close(g.panelNameConst.legionCheckMemberPanel)
sendNotification(g.netConst.CS_LEGION_SET_MEMBERTYPE,{f,c})
end
end
function handleRemoveMember(a,b)
if b then
local c=g.mainData.legionMemberData:removeMemberList(b)
if c>0 then
a._all_member_num=a._all_member_num-1
end
a._removeIndex=c
sendNotification(g.netConst.CS_LEGION_KICKMEMBER)
end
end
function checkIsBattleTime(a)
local b=g.mainData.userdata.guildwar_close
if b then
return false
else
local c=g.timeManager:getServerTime()
local d=require("game.modules.legionBattle.LegionBattleProxy"):ins()
local e,f,h,i,j=d:getAllBattleFightTimer()
local k=10*60
if c>=h and c<i+k then
return true
end
end
end
function checkIsCrossBattleTime(a)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_116)then
return not g.mainData.legionCrossData:checkIsEnd()
else
local b=g.mainData.userdata.cross_clan_battle_close
if b then
return false
end
return true
end
end end)
_R("game/modules/legion/info/LegionPositionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionConst=_RC"LegionConst"
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_clan_position")
a._panel:addEvent(a:createEventTable())
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._btn_position=a._panel:getUIByName("Button_position")
a._btn_position:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",3134)
function updateCell(a,b)
if b then
local c=""
if LegionConst.LEADER==b then
c=lang("legion_reset_leader")
elseif LegionConst.VICE_LEADER==b then
c=lang("leigon_appoint_vice_leader")
elseif LegionConst.ELDERS==b then
c=lang("leigon_appoint_elders")
elseif LegionConst.ORDINARY_MEMBER==b then
c=lang("legion_demoted_member")
end
a._btn_position:setTitleText(c)
end
end
function positionHandler(a)sendNotification(LegionConst.LEGION_APPOINT_NOTE,a._data)end
_B(_M,"createEventTable",2630,"createTabSound",1960) end)
_R("game/modules/legion/join/LegionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionJoinProxy=_RM"legion.join.LegionJoinProxy"
LegionConst=_RC"LegionConst"
_panel=nil
_is_max_num=nil
_B(_M,"dispose",1647)
function ctor(a)
super.ctor(a)
a._proxy=LegionJoinProxy:ins()
a._panel=g.baseJsonUI:new("UI_clan_preview")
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
if g.mainData.legionData:getGuildID()then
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
a._lb_des:setText((a._data and a._data["slogan"])or(a.data and a.data["slogan"])or"")
a._lb_name:setText(a._data["guild_name"])
a._lb_level:setText(tostring(a._data["guild_level"]))
local e=a._data["isApplied"]
if not g.mainData.legionData:getGuildID()then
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
function applyCallBack(a,b,c)
if"applyCountLimit"==b then
g.tipsManager:showTextTips(lang("legion_the_apply_limit"))
return
elseif"joincd"==b then
local d=g.mainData.legionData:getGuildJoinCD()
local e=g.timeManager:getServerTime()
local f=d-e
local h=math.ceil(f/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),h))
return
elseif"ok"==b then
a._data["isApplied"]=true
a:setSelected()
end
end
_B(_M,"createEventTable",2595,"createTabSound",1917) end)
_R("game/modules/legion/join/LegionJoinPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionJoinProxy=_RM"legion.join.LegionJoinProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionCell=_RM"legion.join.LegionCell"
LegionConst=_RC"LegionConst"
_proxy=nil
_list_send_server=nil
_search_send_server=nil
_type=nil
_list_type="list_type"
_search_type="search_type"
function dispose(a)
if not g.mainData.legionData:getGuildID()then
g.assetManager:removeSpriteFrameByName("UI_clan")
g.assetManager:removeSpriteFrameByName("clanBuilding")
end
sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)
a._proxy=nil
a._list_adapter=nil
a._list_send_server=nil
a._search_send_server=nil
a._type=nil
a._list_type=nil
a._search_type=nil
a._inputBox:removeFromParentAndCleanup(true)
a._inputBox=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.netConst.CS_LEGION_SEARCHGUILD,a)
removeNotification(g.netConst.CS_LEGION_GETGUILDLIST,a)
end
function addNoter(a)
regNotification(g.netConst.CS_LEGION_SEARCHGUILD,a.resetSearchList,a)
regNotification(g.netConst.CS_LEGION_GETGUILDLIST,a.resetList,a)
end
function ctor(a)
super.ctor(a)
a._type=a._list_type
a._list_send_server={}
a._search_send_server={}
a._proxy=LegionJoinProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
if not g.mainData.legionData:getGuildID()then
g.assetManager:addSpriteFrameByName("UI_clan")
g.assetManager:addSpriteFrameByName("clanBuilding")
g.stat.sendStat(g.pointConst.POINT_LEGION)
end
a:addNoter()
a:initLayout()
a:setOutSideClose(true)
sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_list")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._img_bg=a._panel:getUIByName("Image_7")
a._btn_search=a._panel:getUIByName("Button_search")
a._btn_search:enableTitleStroke(ccc3(0,0,0),1,true)
a._btn_found=a._panel:getUIByName("Button_found")
a._listview=a._panel:getUIByName("ListView_clan_list")
a._listview:setTouchEnabled(true)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,LegionCell,135,5)
a:resetList()
a._list_adapter:regScorllViewEventCb(a.scrollingEvent,a)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:updateLayout()
end
function updateLayout(a)
local b=ccp(710,550)
local c=ccp(870,550)
if a._inputBox then
a._inputBox:removeFromParentAndCleanup(true)
a._inputBox=nil
end
local d=nil
local e=nil
if g.mainData.legionData:getGuildID()then
a._img_bg:setVisible(false)
a._btn_found:setVisible(false)
a._btn_found:setTouchEnabled(false)
a._btn_search:setPosition(c)
d=CCSize(640,55)
e=ccp(470,555)
else
a._img_bg:setVisible(true)
a._btn_search:setPosition(b)
a._btn_found:setPosition(c)
a._btn_found:setVisible(true)
a._btn_found:setTouchEnabled(true)
d=CCSize(480,55)
e=ccp(382,555)
end
local f=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(d,CCScale9Sprite:create(f))
a._inputBox:setPosition(e)
a._inputBox:setFont("FZY4JW--GB1-0.ttf",22)
a._inputBox:setPlaceHolder(lang("legion_list_search_tips"))
a._inputBox:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setMaxLength(LegionConst.LEGION_SEARCH_LENGTH)
a._inputBox:setInputMode(kEditBoxInputModeSingleLine)
a._inputBox:setReturnType(kKeyboardReturnTypeSend)
a._inputBox:setTouchPriority(a:getTouchPriority()-1)
a._panel:addNode(a._inputBox,1)
end
function scrollingEvent(a,b,c)
local d=a._listview:getScrollToPercentVertical()or 0
if a._list_type==a._type then
local e=a._proxy:getListOffSet()
local f=a._list_send_server[e]
if d and d>=LegionConst.NEXT_PAGE_SERVER_PERCENT and not f then
a._list_send_server[e]=true
a._proxy:sendListServer()
end
elseif a._search_type==a._type then
local g=a._proxy:getSearchOffSet()
local h=a._search_send_server[g]
local i=a._inputBox:getText()
if i and string.len(i)>0 and d and d>=LegionConst.NEXT_PAGE_SERVER_PERCENT and not h then
a._search_send_server[g]=true
a._proxy:newPageSearch(i)
end
end
end
_B(_M,"resetList",2136,"resetSearchList",2138,"searchHandler",6596,"closeHandler",143)
function foundHandler(a)g.moduleManager.open(g.panelNameConst.legionCreatePanel)end
_B(_M,"createEventTable",4204,"createTabSound",3373)
function getName(a)return g.panelNameConst.legionJoinPanel end end)
_R("game/modules/legion/join/LegionJoinProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)LegionConst=require("game.consts.LegionConst")_ins=nil
_all_list=nil _search_list=nil _list_Offset=0 _search_Offset=0 _all_list_num=0 _all_search_num=0
function ins(self)_ins=_ins or self:new()return _ins end
function ctor(self)super.ctor(self)end
function _moduleRequestMethodName(self)return g.netConst.CS_LEGION_GETGUILDLIST end
function _moduleRequestArgs(self)return{0,LegionConst.PGGE_REQUEST_NUM}end
function essentialData(self)return{g.mainData.userdata}end
function parseData(self,data)self._all_list={}self._search_list={}self:addDataToList(self._all_list,data.data)
self._all_list_num=tonumber(data and data.count)or 0 self._list_Offset=(tonumber(data and data.offset)or 0)+LegionConst.PGGE_REQUEST_NUM
end function listServeParse(self,data)if not self._all_list then self._all_list={}end self:addDataToList(self._all_list,data.data)
self._all_list_num=tonumber(data and data.count)or 0 self._list_Offset=(tonumber(data and data.offset)or 0)+LegionConst.PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_GETGUILDLIST)end
function sendListServer(self)if self._list_Offset<self._all_list_num then g.network:sendMsg(g.netConst.CS_LEGION_GETGUILDLIST,
function(ret,args)self:listServeParse(ret)end,{self._list_Offset,LegionConst.PGGE_REQUEST_NUM})end end
function doApply(self,data,instance,callback)if g.mainData.legionData:getGuildID()then g.alertSuspend:showAlert(lang("legion_have_legion"))
return end local joincd=g.mainData.legionData:getGuildJoinCD()local cur_time=g.timeManager:getServerTime()
if cur_time>joincd then g.network:sendMsg(g.netConst.CS_LEGION_APPLY,
function(ret,args)callback(instance,ret,args)end,{data.guild_id})else local left_time=joincd-cur_time
local hour=math.ceil(left_time/3600)g.alertSuspend:showAlert(string.format(lang("legion_quit_cdtime_tips"),hour))
end end function doSearch(self,data)g.network:sendMsg(g.netConst.CS_LEGION_SEARCHGUILD,
function(ret,args)self:seachResponse(ret,args)end,{0,LegionConst.PGGE_REQUEST_NUM,data})end
function seachResponse(self,ret,args)if ret=="sensitive_word"then g.alertSuspend:showAlert(lang("translate_2427"))
return end self._search_list=ret.data self._all_search_num=tonumber(ret.count)self._search_Offset=tonumber(ret.offset)+LegionConst.PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_SEARCHGUILD)end
function newPageSearch(self,data)if self._search_Offset<self._all_search_num then g.network:sendMsg(g.netConst.CS_LEGION_SEARCHGUILD,
function(ret,args)self:newPageSearchResponse(ret,args)end,{self._search_Offset,LegionConst.PGGE_REQUEST_NUM,data})
end end function newPageSearchResponse(self,ret,args)self:addDataToList(self._search_list,ret.data)self._all_search_num=tonumber(ret.count)
self._search_Offset=tonumber(ret.offset)+LegionConst.PGGE_REQUEST_NUM sendNotification(g.netConst.CS_LEGION_SEARCHGUILD)
end function getAllList(self)return self._all_list end
function getSearchList(self)return self._search_list end
function getListOffSet(self)return self._list_Offset end
function getSearchOffSet(self)return self._search_Offset end
function getIndexByGuildId(self,list_data,guildid)if list_data and guildid then for k,v in pairs(list_data)do
if v["guild_id"]and tonumber(v["guild_id"])==tonumber(guildid)then return k end end end end
function addDataToList(self,list_data,data)if list_data and data then local per_data={}for k,v in pairs(list_data)do
per_data[k]=v end for k,v in pairs(data)do if not self:getIndexByGuildId(per_data,v["guild_id"])then
list_data[#list_data+1]=v end end end end
end end,true)
_R("game/modules/legion/setting/LegionIconChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LegionProxy=_RM"legion.LegionProxy"
_isSelect=nil
_index=nil
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=LegionProxy:ins()
a.panel=g.baseJsonUI:new("UI_clan_sign_item")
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
a.my_iconid=g.mainData.legionData:getGuildIconId()
a.my_iconlv=g.mainData.legionData:getGuildLevel()
super.setData(a,b,c)
a._data=g.databaseManager.clanIconReader:getRowById(b)
a.can_choose=a.my_iconlv>=a._data.open_level
a._index=c
a.img_sign:setVisible(false)
a:addItemIcon(a._data)
end
_B(_M,"addItemIcon",7479,"setSelected",2,"cancelSelected",2,"dispose",956) end)
_R("game/modules/legion/setting/LegionIconChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionIconChooseChooseCell=_RM"legion.setting.LegionIconChooseCell"
LegionProxy=_RM"legion.LegionProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=LegionProxy:ins()
a._data=g.databaseManager.clanIconReader:getAllIds()
a:init()
end
function init(a)
a.panel=g.baseJsonUI:new("UI_clan_sign")
a.listview=a.panel:getUIByName("ListView_icon")
a.bt=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,LegionIconChooseChooseCell,150,20,4,180,0)
a._listViewAdapter:resetData(a._data)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=a.panel:getUIByName("Label_title")
b:setText(string.format("%s",lang("legion_modify_icon")))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
end
_B(_M,"createTabEvent",2612,"createTabSound",1933)
function chooseItem(a)
if a.proxy.itemChoose.currentSelected==nil then
a:close()
else
local b={}
b.id=a.proxy.itemChoose.id
if g.mainData.legionData:getGuildIconId()==b.id or a.proxy.itemChoose.id==nil then
a:close()
return
end
a.proxy:sendChangeGuildIcon(a.proxy.itemChoose.id)
a:close()
end
end
_B(_M,"dispose",1283)
function getName(a)return g.panelNameConst.legionIconChoosePanel end end)
_R("game/modules/legion/setting/LegionPasswordPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
_proxy=nil
_type=nil
_B(_M,"dispose",1650)
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionProxy:ins()
a._type=c
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_password")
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
a._inputBox:setMaxLength(LegionConst.LEGION_PASSWORD_LENGTH)
a._inputBox:setTouchPriority(-128)
a._panel:addNode(a._inputBox,2)
end
function sureHandler(a)
local b=a._inputBox:getText()
if b then
local c=a._proxy:checkPassword(b,true)
if c then
if LegionConst.OP_RENAME==a._type then
a._proxy:sendRename(b)
elseif LegionConst.OP_DELETE_LEGION==a._type then
end
end
end
end
_B(_M,"createEventTable",2619)
function getName(a)return g.panelNameConst.legionPasswordPanel end end)
_R("game/modules/legion/setting/LegionRenamePanel",function(...) module(...,_SU"BasePanel",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
_proxy=nil
_B(_M,"dispose",959,"ctor",3173)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_rename")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
local b=a._panel:getUIByName("Label_name")
b:setText(lang("legion_rename"))
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Label_24"):setText(string.format("%s:",lang("spend")))
local c=a._panel:getUIByName("Image_gold")
local d=a._panel:getUIByName("Label_glod")
local e=g.databaseManager.clanReader:getRenameCost()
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
g.moduleManager.open(g.panelNameConst.legionPasswordPanel,LegionConst.OP_RENAME)
end
end
end
_B(_M,"createEventTable",2635,"createTabSound",1965)
function getName(a)return g.panelNameConst.legionRenamePanel end end)
_R("game/modules/legion/setting/LegionResetPasswordPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
_proxy=nil
_B(_M,"dispose",959,"ctor",3173)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_password_set")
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
function getNewCreateEditBox(a)
local b="FZY4JW--GB1-0.ttf"
local c=CCSize(250,50)
local d=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
local e=CCEditBox:create(c,CCScale9Sprite:create(d))
e:setFont(b,22)
e:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
e:setFontColor(ccc3(0xa1,0x93,0x8a))
e:setInputMode(kEditBoxInputModePhoneNumber)
e:setReturnType(kKeyboardReturnTypeDefault)
e:setInputFlag(kEditBoxInputFlagPassword)
e:setMaxLength(LegionConst.LEGION_PASSWORD_LENGTH)
e:setTouchPriority(-128)
return e
end
_B(_M,"sureHandler",5932,"createEventTable",2619,"createTabSound",1933)
function getName(a)return g.panelNameConst.legionResetPasswordPanel end end)
_R("game/modules/legion/setting/LegionSettingPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionProxy=_RM"legion.LegionProxy"
_proxy=nil
_B(_M,"dispose",959,"ctor",3173)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_set")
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
function renameHandler(a)
if a._proxy:checkCanRename(true)then
g.moduleManager.open(g.panelNameConst.legionRenamePanel)
end
end
function clanIconHandler(a)
if a._proxy:checkCanChangeIcon(true)then
g.moduleManager.open(g.panelNameConst.legionIconChoosePanel)
end
end
function passwordHandler(a)
if a._proxy:checkCanSetPassword(true)then
g.moduleManager.open(g.panelNameConst.legionResetPasswordPanel)
end
end
function qqHandler(a)
if a._proxy:checkCanSetQQ(true)then
g.moduleManager.open(g.panelNameConst.legionSettingQQPanel)
end
end
_B(_M,"createEventTable",5897,"createTabSound",5113)
function clickOutSideHandler(a)
sendNotification(g.noteConst.NOTE_LEGION_CLOSE_SETTING)
a:close()
end
function getName(a)return g.panelNameConst.legionSettingPanel end end)
_R("game/modules/legion/setting/LegionSettingQQPanel",function(...) module(...,_SU"BasePanel",_PS)
LegionProxy=_RM"legion.LegionProxy"
LegionConst=_RC"LegionConst"
_proxy=nil
_B(_M,"dispose",959,"ctor",3173)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clan_clanQQ_set")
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
a._inputBox:setMaxLength(LegionConst.LEGION_QQ_LENGTH)
a._inputBox:setTouchPriority(-128)
a._panel:addNode(a._inputBox,2)
end
_B(_M,"setHandler",3926,"createEventTable",2634,"createTabSound",1965,"clickOutSideHandler",143)
function getName(a)return g.panelNameConst.legionSettingQQPanel end end)
