local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RT=_P.rt
_R("game/game_TM/modules_TM/userInfo/UserChangeNamePanel",function(...) module(...,_SM"userInfo.UserChangeNamePanel",_PS)
_M=getfenv(1)
UserInfoProxy=_RT"userInfo.UserInfoProxy"
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_head_changeName_tm")
a:addWidget(a.panel)
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_confirm=a.panel:getUIByName("Button_confirm")
a.image_nameBg=a.panel:getUIByName("Image_nameBg")
a.Label_gold=a.panel:getUIByName("Label_gold")
a.button_confirm:enableTitleStroke(ccc3(0,0,0),1,true)
a.Label_gold:setText(a:getGoldNum())
a:initInput()
end
function confirm(a)
local b=a:getGoldNum()
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,b,true)then
return
end
local c=a.inputBox:getText()
local d=g.stringUtil.utfStrLen(c)
if c==nil or c==""then
g.alertSuspend:showAlert(lang("createUser_str4"))
elseif d>6 then
g.alertSuspend:showAlert(lang("userInfo_6"))
else
if c==g.mainData_TM.userdata.uname then g.alertSuspend:showAlert(lang("userInfo_7"))return end
local e=function()a.Label_gold:setText(a:getGoldNum())end
a.proxy:changeUname(c,b,e)
end
end
function getGoldNum(a)
local b=g.databaseManager_TM.currentConfigReader:getNameChangeCost()
local c=g.util.getCostByTimes(b,g.mainData_TM.userdata.uname_change_num or 1)
return c
end end)
_R("game/game_TM/modules_TM/userInfo/UserInfoPanel",function(...) module(...,_SM"userInfo.UserInfoPanel",_PS)
UserInfoProxy=_RT"userInfo.UserInfoProxy"
UserInfoItem=_RT"userInfo.item.UserInfoItem"
UserSexTransfer=_RT"userInfo.item.UserSexTransfer"
function dataReady(a)
a.panel=g.baseJsonUI:new("UI_head_bg")
a:addWidget(a.panel)
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.imageBg=a.panel:getUIByName("Image_bg")
a.Button_information=a.panel:getUIByName("Button_information")
a.Button_settings=a.panel:getUIByName("Button_settings")
a.bt_settings_transfer=a.panel:getUIByName("Button_settings_transfer")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={}
b[a.Button_information]=function()a:addItemHandler(1)end
b[a.bt_settings_transfer]=function()a:addItemHandler(3)end
a.tabButtons:setButtons(b)
a:addItemHandler(1)
a.tabButtons:setDefaultSelect(a.Button_information)
local c={}
c[a.Button_information]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.bt_settings_transfer]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a:updateTabButtons()
a.imageBg:setTouchEnabled(false)
local d=function()a.imageBg:setTouchEnabled(true)end
g.motionManager:popupItem(a.imageBg,d)
end
function updateTabButtons(a)
local b={}
if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_106,false)then
b[a.bt_settings_transfer]=function()a:addItemHandler(3)end
end
a.Button_settings:setVisible(false)
local c,d=a.Button_settings:getPositionX(),a.Button_settings:getPositionY()
a.bt_settings_transfer:setPosition(ccp(c,d))
a.tabButtons:setDefaultBan(b)
end
function addItemHandler(a,b)
if b==3 then
if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_106,true)then return false end
end
a:clearItem()
if b==1 then
a.item=UserInfoItem:new()
elseif b==3 then
a.item=UserSexTransfer:new()
end
a.item:setPosition(CCPoint(-645/2,-490/2))
a.imageBg:addChild(a.item)
end end)
_R("game/game_TM/modules_TM/userInfo/UserInfoProxy",function()return function(...) module(...,_SM"userInfo.UserInfoProxy",_PS)
local _BaseProxy_TM=require("core.BaseProxy_TM")
_getMainData=_BaseProxy_TM._getMainData
_getDatabaseManager=_BaseProxy_TM._getDatabaseManager
_getNetwork=_BaseProxy_TM._getNetwork
_getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData
_M=getfenv(1)
_ins=nil
_B(_M,"ins",3539)
function onChangeUname(a,b,c,d,e,f)
if b=="ok"then
g.mainData_TM.userdata:delCopper(e)
g.tipsManager:showTextTips(lang("userInfo_8"))
g.mainData_TM.userdata:setUname(d)
g.mainData_TM.userdata.uname_change_num=(tonumber(g.mainData_TM.userdata.uname_change_num)or 0)+1
if f then
f()
end
elseif b=="invalid_char"then
g.alertSuspend:showAlert(lang("createUser_str1"))
elseif b=="sensitive_word"then
g.alertSuspend:showAlert(lang("createUser_str2"))
elseif b=="name_used"then
g.alertSuspend:showAlert(lang("createUser_str3"))
end
end
function transfer(a,b)
g.network:sendMsg("tmTransferSex.transSex",function(c,d)a:onTransfer(c,d,b)end,{})
end
function onTransfer(a,b,c,d)
if b==true then
g.mainData_TM.herosData:getMajorHeroInfo():transferSexChangeHtid(a:getChangeUtid(g.mainData_TM.userdata.utid))
a:setSexChangeNum(a:getSexChangeNum()+1)
if d then
d()
end
end
end end end,true)
_R("game/game_TM/modules_TM/userInfo/item/UserInfoItem",function(...) module(...,_SM"userInfo.item.UserInfoItem",_PS)
UserInfoProxy=_RT"userInfo.UserInfoProxy"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_head_formation")
a:addChild(a.panel)
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Button_add=a.panel:getUIByName("Button_add")
a.Image_endurance_bg=a.panel:getUIByName("Image_endurance_bg")
a.Image_rebel_bg=a.panel:getUIByName("Image_rebel_bg")
a.Image_vip=a.panel:getUIByName("Image_vip")
a.Button_add:setVisible(false)
a.Image_endurance_bg:setVisible(false)
a.Image_rebel_bg:setVisible(false)
a.Image_vip:setVisible(false)
a.label_name=a.panel:getUIByName("Label_name")
a.button_changeName=a.panel:getUIByName("Button_changeName")
a.button_changeHead=a.panel:getUIByName("Button_changeHead")
a.button_changeHead:setVisible(false)
a.image_headFrame=a.panel:getUIByName("Image_headFrame")
a.useravatarbox=g.priceIconFactory_TM:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData_TM.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_4)
a.image_headFrame:addChild(a.useravatarbox,1)
a.panel_battle=a.panel:getUIByName("Panel_battle_number")
a.label_exp=a.panel:getUIByName("Label_exp")
a.progressBar_exp=a.panel:getUIByName("ProgressBar_exp")
a.label_power=a.panel:getUIByName("Label_power")
a.label_level=a.panel:getUIByName("Label_level")
a.label_energy=a.panel:getUIByName("Label_power_naili")
a.label_rebel=a.panel:getUIByName("Label_power_rebel")
a.label_max_tili=a.panel:getUIByName("Label_max_tili")
a.label_max_naili=a.panel:getUIByName("Label_max_naili")
a.label_max_rebel=a.panel:getUIByName("Label_max_rebel")
a.label_max_tili:setVisible(false)
a.label_max_naili:setVisible(false)
a.label_max_rebel:setVisible(false)
a.label_allPowerTime=a.panel:getUIByName("Label_allPowerTime")
a.Label_allRebelTime=a.panel:getUIByName("Label_allPowerTime_rebel")
a.label_allEnergyTime=a.panel:getUIByName("Label_allPowerTime_naili")
g.util.addLabelStrokeHex(a.label_name,"343434")
g.util.addLabelStrokeHex(a.label_exp,"1f2222")
a.button_changeName:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.zhandouliNumber:setPosition(ccp(1,0))
a.panel_battle:addChild(a.zhandouliNumber)
a.zhandouliNumber:setScale(1.2)
a:setData()
a:initTime()
a:refreshUserHeadFrame()
end
function addBindable(a)
g.mainData_TM.userdata:bindSetter("uname",a._unameChange,a)
g.mainData_TM.userdata:bindSetter("execution",a._executionChange,a)
end
function removeBindable(a)
g.mainData_TM.userdata:unbindSetter("uname",a)
g.mainData_TM.userdata:unbindSetter("execution",a)
end
function createHeadEvent(a)
local b={}
b["Button_changeName"]=function()
if g.mainData_TM.userdata.changeName_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2215"),lang("friend_18"),nil)
return
end
g.moduleManager.open(g.panelNameConst_TM.userChangeNamePanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_changeName"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a)
a.label_name:setText(g.mainData_TM.userdata.uname)
local b=g.mainData_TM.herosData:getMajorHeroInfo()
local c,d,e=b:getExpInfo()
a.label_exp:setText(d.."/"..e)
local f=d/e*100
a.progressBar_exp:setPercent(f)
a.label_level:setText(string.format("LV.%s",g.mainData_TM.userdata.level))
a.zhandouliNumber:setText(g.mainData_TM.userdata.fc)
a:_executionChange()
end
function initTime(a)
local b=g.mainData_TM.userdata.execution
local c=g.mainData_TM.userdata:excuLimit()
a.isPowerFull=c<=b
a.nextPowerNum=a:getNextPowerNum()
a.allPowerNum=(c-(b+1))*g.mainData_TM.userdata:recExecutionTime()+a.nextPowerNum
a:resetLabel()
local d=function()a:timeHandler()end
a.timeId=g.timerManager:addTimer(1,d)
end
function timeHandler(a)a.allPowerNum=a.allPowerNum-1 a:resetLabel()end
function resetLabel(a)
if not a.isPowerFull then
if a.allPowerNum<=0 then
a.isPowerFull=true
a.label_max_tili:setVisible(true)
a.label_allPowerTime:setVisible(false)
else
a.label_max_tili:setVisible(false)
a.label_allPowerTime:setVisible(true)
a.label_allPowerTime:setText(g.timeUtil:getTimeString(a.allPowerNum))
end
else
a.label_max_tili:setVisible(true)
a.label_allPowerTime:setVisible(false)
end
end end)
_R("game/game_TM/modules_TM/userInfo/item/UserSexTransfer",function(...) module(...,_SU"BaseUI",_PS)
UserInfoProxy=_RT"userInfo.UserInfoProxy"
COMPOSE_LANGUANG="decompose/baowuhecheng_languang_1"
COMPOSE_FAZHEN="decompose/baowuhecheng_fazhen_1"
TRANSFER_EFFECT="common/xingbiezhuanhuanTX"
_B(_M,"createInstance",239,"ctor",5172)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_head_transfer_sex")
a:addChild(a.panel)
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bt_ok=a.panel:getUIByName("Button_sure")
a.img_gold=a.panel:getUIByName("Image_gold")
a.lb_gold=a.panel:getUIByName("Label_gold")
a.img_left_head=a.panel:getUIByName("Image_headFrame")
a.img_right_head=a.panel:getUIByName("Image_headFrames")
a.lb_intro=a.panel:getUIByName("Label_intro")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_left_head_bg=a.panel:getUIByName("Image_fazen")
a.img_right_head_bg=a.panel:getUIByName("Image_zhenfa")
a.panel_effect=a.panel:getUIByName("Panel_effect")
a.useravatarbox1=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData_TM.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)
a.img_left_head:addChild(a.useravatarbox1,2)
a.useravatarbox2=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData_TM.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)
a.img_right_head:addChild(a.useravatarbox2,2)
local b=g.uiEffectUtil:playArmature("baowuhecheng_fazhen_1",nil,ccp(0,0),0,a.img_left_head_bg)
b:setScale(0.55)
local c=g.uiEffectUtil:playArmature("baowuhecheng_languang_1",nil,ccp(0,0),0,a.img_left_head_bg)
c:setScale(0.8)
local d=g.uiEffectUtil:playArmature("baowuhecheng_fazhen_1",nil,ccp(0,0),0,a.img_right_head_bg)
d:setScale(0.55)
local e=g.uiEffectUtil:playArmature("baowuhecheng_languang_1",nil,ccp(0,0),0,a.img_right_head_bg)
e:setScale(0.8)
a.lb_intro:setText(a.proxy:getSexTransferReader()["intro"])
a.lb_gold:setVisible(false)
a.img_gold:setVisible(false)
a:_setData()
end
function _setData(a)
a:_clearIcons()
a._left_icon=a:createUserHeadByUtid(g.mainData_TM.userdata.utid)
a.img_left_head:addNode(a._left_icon,1)
a._right_icon=a:createUserHeadByUtid(a.proxy:getChangeUtid(g.mainData_TM.userdata.utid))
a.img_right_head:addNode(a._right_icon,1)
if a.proxy:checkCanTransfer()then
a.bt_ok:setTouchEnabled(true)
g.util:shader(a.bt_ok,0)
else
a.bt_ok:setTouchEnabled(false)
g.util:shader(a.bt_ok,1)
end
a.lb_time:setText(string.format(lang("translate_1199"),a.proxy:getCanTransferTimes(),a.proxy:getSexTransferReader()["count"]))
end
_B(_M,"_clearIcons",5271)
_BT(_M,"createUserHeadByUtid",5429)
_B(_M,"createHeadEvent",2643,"createTabSound",1975)
function transfer(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_MACHINE)then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b=function()
local b=function()
a:_setData()
g.alertSuspend:showAlert(lang("translate_1200"))
AudioEngine.playEffectByID(428)
g.moduleManager.close(g.panelNameConst.userInfoPanel)
end
local c="xingbiezhuanhuanTX"
g.uiEffectUtil:playArmatureOnce(c,c,ccp(0,0),1,a.panel_effect,nil,b)
end
local c=function()
g.uiEffectUtil:delayDoCallback(a.panel,4,function()AudioEngine.playEffectByID(461)end)
g.uiEffectUtil:delayDoCallback(a.panel,20,function()AudioEngine.playEffectByID(437)end)
a.proxy:transfer(b)
end
if a.proxy:checkCanTransfer()then
c()
else
g.alertSuspend:showAlert(lang("translate_69"))
end
end
_BT(_M,"dispose",4920) end)
