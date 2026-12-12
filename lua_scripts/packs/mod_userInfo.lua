local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/userInfo/UserChangeNamePanel",function(...)module(...,_SU"BasePanel",_PS)UserInfoProxy
=_RM"userInfo.UserInfoProxy"function ctor(a,b)super.ctor(a,b)a.proxy=a.UserInfoProxy:ins()a.proxy:checkDataAvialable(function
(...)a:dataReady()end)end function dataReady(a)a:initlayout()a:randomName()a:setOutSideClose(true)end function randomName(a)
local b=a.proxy.u_names or{}if#b==0 then local c=function()a:randomName()end a.proxy:getRandomName(c)return end a.inputBox:
setText(b[#b]["name"])b[#b]=nil end function initlayout(a)local b="UI_head_changeName"if g.isGreenPack then b=
"UI_head_changeName_green"end a.panel=g.baseJsonUI:new(b)a:addWidget(a.panel)a.panel:addEvent(a:createHeadEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.button_confirm=a.panel:getUIByName("Button_confirm")a.image_nameBg=a.panel:
getUIByName("Image_nameBg")a.Label_gold=a.panel:getUIByName("Label_gold")a.button_confirm:enableTitleStroke(ccc3(0,0,0),1,
true)a.Label_gold:setText(a:getGoldNum())a:initInput()end function initInput(a)local b=CCSizeMake(200,50)local c=CCSizeMake(b
.width,b.height)local d=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"a.inputBox=CCEditBox:create(c,CCScale9Sprite:
create(d))a.inputBox:setPlaceHolder(lang("userInfo_5"))a.inputBox:setPlaceholderFontColor(ccc3(0xc3,0xc3,0xc3))a.inputBox:
setFont("FZY4JW--GB1-0.ttf",24)a.inputBox:setFontColor(ccc3(0xff,0xff,0xff))a.inputBox:setMaxLength(15)a.inputBox:
setInputMode(kEditBoxInputModeSingleLine)a.inputBox:setReturnType(kKeyboardReturnTypeSend)a.inputBox:setTouchPriority(-128)a.
inputBox:setPosition(ccp(510,355))a:addChild(a.inputBox)end function createHeadEvent(a)local b={}b["Button_random"]=function(
)a:randomName()end b["Button_confirm"]=function()a:confirm()end return b end function createTabSound(a)local b={}b[
"Button_random"]=g.soundConst.SOUND_CREATEUSER_DICE b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function confirm(a)local b=a:getGoldNum()if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,b,true)then return
end local c=a.inputBox:getText()local d=g.stringUtil.utfStrLen(c)if c==nil or c==""then g.alertSuspend:showAlert(lang(
"createUser_str4"))elseif d>15 then g.alertSuspend:showAlert(lang("userInfo_6"))else if c==g.mainData.userdata.uname then g.
alertSuspend:showAlert(lang("userInfo_7"))return end local e=function()a.Label_gold:setText(a:getGoldNum())end a.proxy:
changeUname(c,b,e)end end function getGoldNum(a)local b=g.databaseManager.currentConfigReader:getNameChangeCost()local c=g.
util.getCostByTimes(b,g.mainData.userdata.uname_change_num)return c end _B(_M,"dispose",224)function getName(a)return g.
panelNameConst.userChangeNamePanel end end)_R("game/modules/userInfo/UserInfoPanel",function(...)module(...,_SU"BasePanel",
_PS)TabButtonList=_RU"TabButtonList"UserInfoProxy=_RM"userInfo.UserInfoProxy"UserInfoItem=_RM"userInfo.item.UserInfoItem"
UserSetItem=_RM"userInfo.item.UserSetItem"UserSexTransfer=_RM"userInfo.item.UserSexTransfer"function ctor(a,b)super.ctor(a,b)
a.proxy=a.UserInfoProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)a:setOutSideClose(true)end function
dataReady(a)a.panel=g.baseJsonUI:new("UI_head_bg")a:addWidget(a.panel)a.panel:addEvent(a:createHeadEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.imageBg=a.panel:getUIByName("Image_bg")a.Button_information=a.panel:getUIByName(
"Button_information")a.Button_settings=a.panel:getUIByName("Button_settings")a.bt_settings_transfer=a.panel:getUIByName(
"Button_settings_transfer")a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),
ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}b[a.Button_information]=function()a:addItemHandler(1
)end b[a.Button_settings]=function()a:addItemHandler(2)end b[a.bt_settings_transfer]=function()a:addItemHandler(3)end a.
tabButtons:setButtons(b)a:addItemHandler(1)a.tabButtons:setDefaultSelect(a.Button_information)local c={}c[a.
Button_information]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON c[a.Button_settings]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON c[a.
bt_settings_transfer]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:setTouchBeginSoundMap(c)a:updateTabButtons()a.
imageBg:setTouchEnabled(false)local d=function()a.imageBg:setTouchEnabled(true)end g.motionManager:popupItem(a.imageBg,d)end
function updateTabButtons(a)local b={}if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_106,false)then b[
a.bt_settings_transfer]=function()a:addItemHandler(3)end end a.tabButtons:setDefaultBan(b)end function addItemHandler(a,b)if
b==3 then if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_106,true)then return false end end a:
clearItem()if b==1 then a.item=UserInfoItem:new()elseif b==2 then a.item=UserSetItem:new()elseif b==3 then a.item=
UserSexTransfer:new()end a.item:setPosition(CCPoint(-645/2,-490/2))a.imageBg:addChild(a.item)end function clearItem(a)if a.
item and not tolua.isnull(a.item)then a.item:dispose()a.item:removeFromParentAndCleanup(true)end a.item=nil end _B(_M,
"createHeadEvent",533,"createTabSound",533)function dispose(a)a:clearItem()a.proxy=nil super.dispose(a)end function getName(a
)return g.panelNameConst.userInfoPanel end end)_R("game/modules/userInfo/UserInfoProxy",function(...)module(...,_SC
"BaseProxy",_PS)_B(_M,"ins",951)TYPE_EFFECT="type_effect"TYPE_BG_MUSIC="type_backgroundMusic"function ctor(a)super.ctor(a)a.
u_names=nil end function getHeadData(a)tab={"shop_head_3","shop_head_1","shop_head_2"}return tab end function
isBackgroundMusicOpen(a)return AudioEngine.isBackgroundMusicOpen()end function isEffectOpen(a)return AudioEngine.
isEffectOpen()end function setConfigByType(a,b,c)if b==TYPE_BG_MUSIC then sendNotification(g.noteConst.
BACKGROUND_MUSIC_SWITCH,c)elseif b==TYPE_EFFECT then AudioEngine.setEffectsSwitch(c)end end function changeUname(a,b,c,d)
local e=function(e,f)a:onChangeUname(e,f,b,c,d)end g.network:sendMsg(g.netConst.CS_USER_CHANGE_U_NAME,e,{b})end function
onChangeUname(a,b,c,d,e,f)if b=="ok"then g.mainData.userdata:delGoldRecharge(e)g.tipsManager:showTextTips(lang("userInfo_8"))
g.mainData.userdata:setUname(d)g.mainData.userdata.uname_change_num=g.mainData.userdata.uname_change_num+1 if f then f()end
elseif b=="invalid_char"then g.alertSuspend:showAlert(lang("createUser_str1"))elseif b=="sensitive_word"then g.alertSuspend:
showAlert(lang("createUser_str2"))elseif b=="name_used"then g.alertSuspend:showAlert(lang("createUser_str3"))end end function
getRandomName(a,b)local c=20 local d=a:getGenderByUtid(g.mainData.userdata.utid)local e=function(c,d)a:onGetRandomName(c,d,b)
end g.network:sendMsg(g.netConst.CS_USER_GET_RANDOM_NAME,e,{c,d})end function onGetRandomName(a,b,c,d)a.u_names=b if d then
d()end end function getGenderByUtid(a,b)local c={}c[1]=0 c[2]=1 return c[b]end function getFC(a)return g.mainData.userdata.fc
end function essentialData(a)return{g.mainData.herosData,g.mainData.userSexTransferData}end function getChangeUtid(a,b)for c,
d in ipairs(g.databaseManager.currentConfigReader:getHeroUtidMap())do for e,f in pairs(d)do if b==e then return f end end end
end function getSexTransferReader(a)return g.databaseManager.sexTransferReader:getRowById(1)end function getGoldByTimes(a,b)
for c,d in ipairs(a:getSexTransferReader()["cost"])do if b<d[1]then return d[2]end end end function checkCanTransfer(a)return
a:getSexChangeNum()<a:getSexTransferReader()["count"]end function getCanTransferTimes(a)return a:getSexTransferReader()[
"count"]-a:getSexChangeNum()end function getSexChangeNum(a)return g.mainData.userSexTransferData:getCount()end function
setSexChangeNum(a,b)g.mainData.userSexTransferData:setCount(b)end function transfer(a,b)g.network:sendMsg(
"transferSex.transSex",function(c,d)a:onTransfer(c,d,b)end,{})end function onTransfer(a,b,c,d)if b==true then g.spendManager:
spendByInfo(g.priceTypeConst.GOLD,a:getGoldByTimes(a:getSexChangeNum()))g.mainData.herosData:getMajorHeroInfo():
transferSexChangeHtid(a:getChangeUtid(g.mainData.userdata.utid))a:setSexChangeNum(a:getSexChangeNum()+1)if d then d()end end
end end)_R("game/modules/userInfo/item/UserInfoCheckBoxBtn",function(...)module(...,_SU"BaseUI",_PS)function ctor(a)a.
isSelected=true a.btnPos={}a.btnPos[1]=ccp(35,25)a.btnPos[2]=ccp(105,25)a:initlayout()end function initlayout(a)a.panel=g.
baseJsonUI:new("UI_head_setButton")a:addChild(a.panel)a.panel:addEvent(a:createHeadEvent())a.img_set_l=a.panel:getUIByName(
"Image_set_left")a.img_set_r=a.panel:getUIByName("Image_set_right")a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createHeadEvent(a)local b={}b["Panel_touch"]=function()a.isSelected=not a.isSelected a:setBtnState()if a.cbFun then
a.cbFun(a.isSelected)end end return b end _B(_M,"createTabSound",2006,"setData",36)function eventHandler(a,b)a.cbFun=b end
function setSelectedState(a,b)a.isSelected=b if a.isSelected then a.img_set_l:setVisible(true)a.img_set_r:setVisible(false)
else a.img_set_l:setVisible(false)a.img_set_r:setVisible(true)end end function getSelectedState(a)return a.isSelected end
function setBtnState(a)local b=nil if a.isSelected then b=a.btnPos[1]a.img_set_l:setVisible(true)a.img_set_r:setVisible(false
)else b=a.btnPos[2]a.img_set_l:setVisible(false)a.img_set_r:setVisible(true)end end _B(_M,"createInstance",239,"dispose",224)
end)_R("game/modules/userInfo/item/UserInfoItem",function(...)module(...,_SU"BaseUI",_PS)UserInfoProxy=_RM
"userInfo.UserInfoProxy"NOTE_USERHEAD="info_getUserHead"function ctor(a,b)super.ctor(a,b)a.timeId=-1 a.proxy=a.UserInfoProxy:
ins()a:initLayout()a:addBindable()a:addNoter()a:refreshUserHead()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_head_formation")a:addChild(a.panel)a.panel:addEvent(a:createHeadEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")a.button_changeName=a.panel:getUIByName("Button_changeName")a.button_changeHead
=a.panel:getUIByName("Button_changeHead")a.image_headFrame=a.panel:getUIByName("Image_headFrame")a.useravatarbox=g.
priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_4)
a.image_headFrame:addChild(a.useravatarbox,1)a.panel_battle=a.panel:getUIByName("Panel_battle_number")a.label_exp=a.panel:
getUIByName("Label_exp")a.progressBar_exp=a.panel:getUIByName("ProgressBar_exp")a.label_power=a.panel:getUIByName(
"Label_power")a.label_level=a.panel:getUIByName("Label_level")a.label_energy=a.panel:getUIByName("Label_power_naili")a.
label_rebel=a.panel:getUIByName("Label_power_rebel")a.label_max_tili=a.panel:getUIByName("Label_max_tili")a.label_max_naili=a
.panel:getUIByName("Label_max_naili")a.label_max_rebel=a.panel:getUIByName("Label_max_rebel")a.label_max_tili:setVisible(
false)a.label_max_naili:setVisible(false)a.label_max_rebel:setVisible(false)a.label_allPowerTime=a.panel:getUIByName(
"Label_allPowerTime")a.Label_allRebelTime=a.panel:getUIByName("Label_allPowerTime_rebel")a.label_allEnergyTime=a.panel:
getUIByName("Label_allPowerTime_naili")g.util.addLabelStrokeHex(a.label_name,"343434")g.util.addLabelStrokeHex(a.label_exp,
"1f2222")a.button_changeName:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_changeHead:enableTitleStroke(ccc3(0x5c,
0x33,0x20),1,true)a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)a:addChild(a.vipNumber)a.vipNumber:
setPosition(ccp(113,343))a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.zhandouliNumber:
setPosition(ccp(1,0))a.panel_battle:addChild(a.zhandouliNumber)a.zhandouliNumber:setScale(1.2)a:setData()a:initTime()a:
refreshUserHeadFrame()end _B(_M,"addNoter",4436,"removeNoter",3168)function refreshUserHead(a,b)local c=g.mainData.herosData:
getMajorHeroInfo()local d=g.userHeadManager:getUserHead(g.pid,nil,100,100,g.mainData.userdata.utid,NOTE_USERHEAD,c:
getQuality(),g.mainData.userdata.dress_id)a:addHead(d)end _B(_M,"refreshUserHeadFrame",2965,"addHeadHandler",940)function
addHead(a,b)a:removeUserHead()a.userImage=b if a.userImage then a.userImage:setAnchorPoint(CCPoint(0.5,0.5))a.image_headFrame
:addNode(a.userImage)end end _B(_M,"removeUserHead",2259)function addBindable(a)g.mainData.userdata:bindSetter("uname",a.
_unameChange,a)g.mainData.userdata:bindSetter("execution",a._executionChange,a)g.mainData.userdata:bindSetter("energy",a.
_energyChange,a)g.mainData.rebelData:bindSetter("atk_count",a.rebelChange,a)end function removeBindable(a)g.mainData.userdata
:unbindSetter("uname",a)g.mainData.userdata:unbindSetter("execution",a)g.mainData.userdata:unbindSetter("energy",a)g.mainData
.rebelData:unbindSetter("atk_count",a)end function _executionChange(a)local b=g.mainData.userdata.execution local c=g.
mainData.userdata:excuLimit()local d=string.format("%s/%s",b,c)a.label_power:setText(d)end function _energyChange(a)local b=g
.mainData.userdata.energy local c=g.mainData.userdata:energyLimit()local d=string.format("%s/%s",b,c)a.label_energy:setText(d
)end function rebelChange(a)local b=g.mainData.rebelData:getAttackNumLimit()local c=g.mainData.rebelData.atk_count or b local
d=string.format("%s/%s",c,b)a.label_rebel:setText(d)end function _unameChange(a)a.label_name:setText(g.mainData.userdata.
uname)end function createHeadEvent(a)local b={}b["Button_changeHead"]=function()g.moduleManager.open(g.panelNameConst.
changeHeadFramePanel)end b["Button_changeName"]=function()if g.mainData.userdata.changeName_close then g.alertManager:
showConfirmAlert(lang("friend_20"),lang("translate_2215"),lang("friend_18"),nil)return end g.moduleManager.open(g.
panelNameConst.userChangeNamePanel)end b["Button_add"]=function()g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=
22102})end b["Button_add_naili"]=function()g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=22202})end b[
"Button_add_rebel"]=function()g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=15007})end return b end function
createTabSound(a)local b={}b["Button_changeHead"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_changeName"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_add_naili"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_add_rebel"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function setData(a)a.label_name:
setText(g.mainData.userdata.uname)local b=g.mainData.herosData:getMajorHeroInfo()local c,d,e=b:getExpInfo()a.label_exp:
setText(d.."/"..e)local f=d/e*100 a.progressBar_exp:setPercent(f)a.vipNumber:setText(g.mainData.userdata.vip)a.label_level:
setText(string.format("LV.%s",g.mainData.userdata.level))a.zhandouliNumber:setText(g.mainData.userdata.fc)a:_energyChange()a:
_executionChange()a:rebelChange()end function initTime(a)local b=g.mainData.userdata.execution local c=g.mainData.userdata.
energy local d=g.mainData.userdata:excuLimit()local e=g.mainData.userdata:energyLimit()local f=g.mainData.rebelData:
getAttackNumLimit()local h=g.mainData.rebelData.atk_count or f a.isPowerFull=d<=b a.isEnergyFull=e<=c a.isRebelFull=f<=h a.
nextPowerNum=a:getNextPowerNum()a.nextEnergyNum=a:getNextEnergyNum()a.allPowerNum=(d-(b+1))*g.mainData.userdata:
recExecutionTime()+a.nextPowerNum a.allEnergyNum=(e-(c+1))*g.mainData.userdata.energy_recovertime+a.nextEnergyNum a.
allRebelNum=g.mainData.rebelData:getTotalRecoveryTime()or 0 a:resetLabel()local i=function()a:timeHandler()end a.timeId=g.
timerManager:addTimer(1,i)end function getNextPowerNum(a)local b=g.mainData.userdata.e_lastTime local c=b+g.mainData.userdata
:recExecutionTime()local d=g.timeManager:getServerTime()local e=(math.floor(c-d))return e end function getNextEnergyNum(a)
local b=g.mainData.userdata.energy_lastTime local c=b+g.mainData.userdata.energy_recovertime local d=g.timeManager:
getServerTime()local e=(math.floor(c-d))return e end _B(_M,"closeTime",2964)function timeHandler(a)a.allPowerNum=a.
allPowerNum-1 a.allEnergyNum=a.allEnergyNum-1 a.allRebelNum=a.allRebelNum-1 a:resetLabel()end function resetLabel(a)if not a.
isPowerFull then if a.allPowerNum<=0 then a.isPowerFull=true a.label_max_tili:setVisible(true)a.label_allPowerTime:
setVisible(false)else a.label_max_tili:setVisible(false)a.label_allPowerTime:setVisible(true)a.label_allPowerTime:setText(g.
timeUtil:getTimeString(a.allPowerNum))end else a.label_max_tili:setVisible(true)a.label_allPowerTime:setVisible(false)end if
not a.isEnergyFull then if a.allEnergyNum<=0 then a.isEnergyFull=true a.label_max_naili:setVisible(true)a.label_allEnergyTime
:setVisible(false)else a.label_max_naili:setVisible(false)a.label_allEnergyTime:setVisible(true)a.label_allEnergyTime:
setText(g.timeUtil:getTimeString(a.allEnergyNum))end else a.label_max_naili:setVisible(true)a.label_allEnergyTime:setVisible(
false)end if not a.isRebelFull then if a.allRebelNum<=0 then a.isRebelFull=true a.label_max_rebel:setVisible(true)a.
Label_allRebelTime:setVisible(false)else a.label_max_rebel:setVisible(false)a.Label_allRebelTime:setVisible(true)a.
Label_allRebelTime:setText(g.timeUtil:getTimeString(a.allRebelNum))end else a.label_max_rebel:setVisible(true)a.
Label_allRebelTime:setVisible(false)end end _B(_M,"createInstance",239)function dispose(a)a:closeTime()a:removeBindable()a:
removeNoter()a.useravatarbox:dispose()a.panel=nil a.proxy=nil super.dispose(a)end end)_R(
"game/modules/userInfo/item/UserSetItem",function(...)module(...,_SU"BaseUI",_PS)UserInfoProxy=_RM"userInfo.UserInfoProxy"
UserInfoCheckBoxBtn=_RM"userInfo.item.UserInfoCheckBoxBtn"function ctor(a,b)super.ctor(a,b)a.proxy=UserInfoProxy:ins()a:
initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_head_settings")a:addChild(a.panel)a.panel:addEvent(a:
createHeadEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_bgMusic=a.panel:getUIByName("Label_music")a.
label_sound=a.panel:getUIByName("Label_effect")a.label_push=a.panel:getUIByName("Label_push")a.label_ui_effect=a.panel:
getUIByName("Label_ui_effect")a.label_bgMusic:setText(lang("userInfo_1"))a.label_sound:setText(lang("userInfo_2"))a.
label_push:setText(lang("userInfo_3"))a.label_ui_effect:setText(lang("userInfo_4"))a.label_sever_name=a.panel:getUIByName(
"Label_sever_name")a.label_id_number=a.panel:getUIByName("Label_id_number")a.label_sever_name:setText(g.server.name)if g.
isSDK then a.label_id_number:setText(g.loginHash.feignRoleId)else a.label_id_number:setText(lang("translate_612")..g.pid)end
a.button_notice=a.panel:getUIByName("Button_notice")a.button_GM=a.panel:getUIByName("Button_GM")a.button_out=a.panel:
getUIByName("Button_out")a.button_userCenter=a.panel:getUIByName("Button_user_center")a.Button_real=a.panel:getUIByName(
"Button_real")a.Button_clean=a.panel:getUIByName("Button_clean")a.Button_user_tieba=a.panel:getUIByName("Button_user_tieba")a
.Button_quicken=a.panel:getUIByName("Button_quicken")a.Button_delete=a.panel:getUIByName("Button_delete")local b=g.SDKUtil.
getUserCenterName()if b=="null"then a.button_userCenter:setVisible(false)else a.button_userCenter:setTitleText(b)end if g.
sdkLoginData and g.sdkLoginData.isForceRealName then a.Button_real:setVisible(true)else a.Button_real:setVisible(false)end a.
button_userCenter:setVisible(false)a.Button_real:setVisible(false)a.Button_clean:setVisible(false)a.Button_user_tieba:
setVisible(false)local c=not g.SDKUtil.getAppleReviewState()a.button_GM:setVisible(c)a.button_notice:setVisible(c)a.
Button_delete:setVisible(not c)a.button_notice:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_GM:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.button_out:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_userCenter:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.Button_real:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.Button_clean:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.Button_user_tieba:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.Button_quicken:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)local bgImg=a.panel:getUIByName("Image_bg")if bgImg and a.Button_quicken then local fb=a.Button_quicken:clone()fb:setName("Button_fpsLimit")fb:setVisible(true)fb:setTouchEnabled(true)fb:setPosition(ccp(500,140))fb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)fb:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:toggleFpsLimit()end end)bgImg:addChild(fb,12)a.Button_fpsLimit=fb a:_updateFpsBtnLabel()local ub=a.Button_quicken:clone()ub:setName("Button_uiEffectSpeed")ub:setVisible(true)ub:setTouchEnabled(true)ub:setPosition(ccp(500,215))ub:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)ub:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:toggleUiEffectSpeed()end end)bgImg:addChild(ub,12)a.Button_uiEffectSpeed=ub a:_updateUiSpeedBtnLabel()end a:initSetBtn()a:setData()a:addBindable()a:quickenBtnShow()end function _updateUiSpeedBtnLabel(a)if not a.Button_uiEffectSpeed or(tolua and tolua.isnull and tolua.isnull(a.Button_uiEffectSpeed))then return end local lbl=(g and g.uiEffectUtil and g.uiEffectUtil.getSpeedLabel and g.uiEffectUtil.getSpeedLabel())or"3x"a.Button_uiEffectSpeed:setTitleText("Hiệu ứng: "..lbl)end function toggleUiEffectSpeed(a)if g and g.uiEffectUtil and g.uiEffectUtil.cycleSpeedMode then g.uiEffectUtil.cycleSpeedMode()end a:_updateUiSpeedBtnLabel()local lbl=(g and g.uiEffectUtil and g.uiEffectUtil.getSpeedLabel and g.uiEffectUtil.getSpeedLabel())or"3x"if g.alertSuspend and g.alertSuspend.showAlert then g.alertSuspend:showAlert("Tốc độ hiệu ứng UI: "..lbl)end end function _updateFpsBtnLabel(a)if not a.Button_fpsLimit or(tolua and tolua.isnull and tolua.isnull(a.Button_fpsLimit))then return end local ud=CCUserDefault:sharedUserDefault()local fps=ud:getIntegerForKey("note_fps_limit")if fps~=30 then fps=60 end a.Button_fpsLimit:setTitleText(fps==30 and"FPS: 30 (Eco)"or"FPS: 60")end function toggleFpsLimit(a)local ud=CCUserDefault:sharedUserDefault()local cur=ud:getIntegerForKey("note_fps_limit")local nxt=(cur==30)and 60 or 30 ud:setIntegerForKey("note_fps_limit",nxt)ud:flush()CCDirector:sharedDirector():setAnimationInterval(1/nxt)a:_updateFpsBtnLabel()if g.alertSuspend and g.alertSuspend.showAlert then g.alertSuspend:showAlert(nxt==30 and"Đã bật 30 FPS (Tiết kiệm GPU)"or"Đã bật 60 FPS (Mượt)")end end function
initSetBtn(a)a.checkBox_bgMusic=UserInfoCheckBoxBtn:new()a.checkBox_sound=UserInfoCheckBoxBtn:new()a.checkBox_bgMusic:
setPosition(ccp(145,415))a.checkBox_sound:setPosition(ccp(460,415))a:addChild(a.checkBox_bgMusic)a:addChild(a.checkBox_sound)
end function setData(a)a.checkBox_bgMusic:setSelectedState(a.proxy:isBackgroundMusicOpen())a.checkBox_sound:setSelectedState(
a.proxy:isEffectOpen())local b=function(b,c)local d=a.checkBox_bgMusic:getSelectedState()a.proxy:setConfigByType(a.proxy.
TYPE_BG_MUSIC,d)end a.checkBox_bgMusic:eventHandler(b)local c=function(b,c)local d=a.checkBox_sound:getSelectedState()a.proxy
:setConfigByType(a.proxy.TYPE_EFFECT,d)end a.checkBox_sound:eventHandler(c)end function createHeadEvent(a)local b={}b[
"Button_notice"]=function()g.moduleManager.open(g.panelNameConst.loginNoticePanel)end b["Button_GM"]=function()g.
moduleManager.open(g.panelNameConst.gameMasterPanel)end b["Button_user_center"]=function()g.SDKUtil.enterUserCenter()end b[
"Button_real"]=function()g.SDKUtil.verifyIdentity()end b["Button_clean"]=function()local b=lang("translate_1050")local c=
function()a:removeDir()end local d=lang("friend_18")local e=nil local f=lang("friend_19")local h=lang("translate_1051")g.
alertManager:showAlert(b,c,d,e,f,h)end b["Button_out"]=function()if g and g.layerManager and g.layerManager.touchEffectLayer and g.layerManager.touchEffectLayer.quicken and not(tolua and tolua.isnull and tolua.isnull(g.layerManager.touchEffectLayer.quicken))then g.layerManager.touchEffectLayer.quicken:setVisible(false)end pcall(function()require("core.TMContext").exit()end)rawset(_G,"IS_IN_TM",false)if g and g.isSDK and g.SDKUtil and type(g.SDKUtil.logout)=="function"then g.SDKUtil.logout()else if g and g.SDKUtil and type(g.SDKUtil.clearAuthSession)=="function"then g.SDKUtil.clearAuthSession()end if g and g.network then g.network:close()end restartGame({clearAuth=true})end end b["Button_user_tieba"]=function()a:onTieBa()end b[
"Button_quicken"]=function()a:quicken()end b["Button_delete"]=function()a:deleteAccount()end return b end function
createTabSound(a)local b={}b["Button_notice"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_GM"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_out"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_user_center"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_real"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_clean"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_user_tieba"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_quicken"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_delete"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function onTieBa(a)local b={}local c
=g.config.screenSize b.url=
"https://tieba.baidu.com/mo/q/wise-grow-operate/downloadMidPage?bgImg=6&wakeupConf=6&autoClick=0&isDown=0&isAppstore=1&downInfo=6&source=6"
b.webW=c.width b.webH=c.height b.webPx=0 b.webPy=0 b.showCloseBtn="1"b.showBg="0"g.SDKUtil.openCustomWebView(b)end function
removeDir(a)g.util:removeDir(g.writablePath.."Resources")BTUtil:exitNow()end _B(_M,"createInstance",239)function
deleteAccount(a)local b=function(a)local b=lang("translate_3391")if type(a)=="table"and tonumber(a.errornu)==0 then pcall(function()require("core.TMContext").exit()end)rawset(_G,"IS_IN_TM",false)if g and g.isSDK and g.SDKUtil and type(g.SDKUtil.logout)=="function"then g.SDKUtil.logout()else if g and g.SDKUtil and type(g.SDKUtil.clearAuthSession)=="function"then g.SDKUtil.clearAuthSession()end if g and g.network then g.network:close()end restartGame({clearAuth=true})end return end g.tipsManager:showTextTips(b)end g.SDKUtil.deleteAccount(b)end
function quicken(a)g.moduleManager.open(g.panelNameConst.quickenPanel)end function quickenBtnShow(a)a.Button_quicken:setVisible(true)end function
addBindable(a)g.mainData.userdata:bindSetter("level",a.quickenBtnShow,a)end function dispose(a)a.Button_uiEffectSpeed=nil a.Button_fpsLimit=nil a.panel=nil a.proxy=nil g.
mainData.userdata:unbindSetter("level",a)super.dispose(a)end end)_R("game/modules/userInfo/item/UserSexTransfer",function(...
)module(...,_SU"BaseUI",_PS)UserInfoProxy=_RM"userInfo.UserInfoProxy"COMPOSE_LANGUANG="decompose/baowuhecheng_languang_1"
COMPOSE_FAZHEN="decompose/baowuhecheng_fazhen_1"TRANSFER_EFFECT="common/xingbiezhuanhuanTX"_B(_M,"createInstance",239,"ctor",
5172)function initLayout(a)a.panel=g.baseJsonUI:new("UI_head_transfer_sex")a:addChild(a.panel)a.panel:addEvent(a:
createHeadEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_ok=a.panel:getUIByName("Button_sure")a.img_gold=a.
panel:getUIByName("Image_gold")a.lb_gold=a.panel:getUIByName("Label_gold")a.img_left_head=a.panel:getUIByName(
"Image_headFrame")a.img_right_head=a.panel:getUIByName("Image_headFrames")a.lb_intro=a.panel:getUIByName("Label_intro")a.
lb_time=a.panel:getUIByName("Label_time")a.img_left_head_bg=a.panel:getUIByName("Image_fazen")a.img_right_head_bg=a.panel:
getUIByName("Image_zhenfa")a.panel_effect=a.panel:getUIByName("Panel_effect")a.useravatarbox1=g.priceIconFactory:
createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)a.img_left_head:
addChild(a.useravatarbox1,2)a.useravatarbox2=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData.
userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)a.img_right_head:addChild(a.useravatarbox2,2)local b=g.uiEffectUtil:
playArmature("baowuhecheng_fazhen_1",nil,ccp(0,0),0,a.img_left_head_bg)b:setScale(0.55)local c=g.uiEffectUtil:playArmature(
"baowuhecheng_languang_1",nil,ccp(0,0),0,a.img_left_head_bg)c:setScale(0.8)local d=g.uiEffectUtil:playArmature(
"baowuhecheng_fazhen_1",nil,ccp(0,0),0,a.img_right_head_bg)d:setScale(0.55)local e=g.uiEffectUtil:playArmature(
"baowuhecheng_languang_1",nil,ccp(0,0),0,a.img_right_head_bg)e:setScale(0.8)a.lb_intro:setText(a.proxy:getSexTransferReader()
["intro"])a:_setData()end function _setData(a)a:_clearIcons()a._left_icon=a:createUserHeadByUtid(g.mainData.userdata.utid)a.
img_left_head:addNode(a._left_icon,1)a._right_icon=a:createUserHeadByUtid(a.proxy:getChangeUtid(g.mainData.userdata.utid))a.
img_right_head:addNode(a._right_icon,1)local b=a.proxy:getGoldByTimes(a.proxy:getSexChangeNum())if a.proxy:checkCanTransfer()
and b then a.lb_gold:setVisible(true)a.img_gold:setVisible(true)a.lb_gold:setText(b)a.bt_ok:setTouchEnabled(true)g.util:
shader(a.bt_ok,0)else a.lb_gold:setVisible(false)a.img_gold:setVisible(false)a.bt_ok:setTouchEnabled(false)g.util:shader(a.
bt_ok,1)end a.lb_time:setText(string.format(lang("translate_1199"),a.proxy:getCanTransferTimes(),a.proxy:
getSexTransferReader()["count"]))end _B(_M,"_clearIcons",5271,"createUserHeadByUtid",5429,"createHeadEvent",2643,
"createTabSound",1975)function transfer(a)local b=function()local b=function()a:_setData()g.alertSuspend:showAlert(lang(
"translate_1200"))AudioEngine.playEffectByID(428)g.moduleManager.close(g.panelNameConst.userInfoPanel)end local c=
"xingbiezhuanhuanTX"g.uiEffectUtil:playArmatureOnce(c,c,ccp(0,0),1,a.panel_effect,nil,b)end local c=function()g.uiEffectUtil:
delayDoCallback(a.panel,4,function()AudioEngine.playEffectByID(461)end)g.uiEffectUtil:delayDoCallback(a.panel,20,function()
AudioEngine.playEffectByID(437)end)a.proxy:transfer(b)end local d=a.proxy:getGoldByTimes(a.proxy:getSexChangeNum())local e={
cancelCb=nil,sureCb=c,tip1=string.format(lang("translate_1201"),d),tip2=nil,spendNum=d,title=lang("friend_20"),cancelBtnText=
lang("friend_19"),sureBtnText=lang("friend_18")}if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d,true)then g.
moduleManager.open(g.panelNameConst.spendGoldPanel,e)end end _B(_M,"dispose",4920)end)_R("game/modules/userInfo/UserQuanxianTipsPanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b,c)super.ctor(a)a.id=c or 1 a:initTipData()a:initLayout()a:setOutSideClose(true)end function initTipData(a)a.tipsData={[1]={lang("translate_3064"),lang("translate_3065"),lang("translate_3066"),lang("translate_3067"),lang("translate_3068")},[2]={lang("translate_3069"),lang("translate_3065"),lang("translate_3066"),lang("translate_3070"),lang("translate_3068")},[3]={lang("translate_3071"),lang("translate_3065"),lang("translate_3066"),lang("translate_3072"),lang("translate_3068")},[4]={lang("ui_3759"),lang("translate_3065"),lang("translate_3074"),lang("translate_3075"),lang("translate_3068")}}end function initLayout(a)a.panel=g.baseJsonUI:new("UI_head_quanxian_tips")a:addWidget(a.panel)local b=a.tipsData[a.id]or a.tipsData[1]for c=1,5 do a["label_"..c]=a.panel:getUIByName("Label_text"..c)a["label_"..c]:setText(b[c]or"")end end function getName(a)return g.panelNameConst.userQuanxianTipsPanel end end)
