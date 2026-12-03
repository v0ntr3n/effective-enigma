local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/createUser/CreateUserProxy",function(...) module(...,_SC"BaseProxy",_PS)
function ctor(a)
super.ctor(a)
a.manNames={}
a.womanNames={}
end
_ins=nil
_B(_M,"ins",951)
function getRandomName(a,b,c)
local d=20
local e=function(d,e)a:onGetRandomName(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_USER_GET_RANDOM_NAME,e,{d,b})
end
function onGetRandomName(a,b,c,d,e)
local f=b or{}
if#f==0 then
g.alertSuspend:showAlert(lang("createUser_1"))
f={"","","","","","","","","","","","","","",""}
end
if d==1 then
a.manNames=f
else
a.womanNames=f
end
if e then
e()
end
end
function createUser(a,b,c,d)
local e=function(b,c)a:onCreateUser(b,c,d)end
g.network:sendMsg(g.netConst.CS_USER_CREATEUSER,e,{b,c})
end
function onCreateUser(a,b,c,d)
if b=="ok"then
if d then d()end
elseif b=="invalid_char"then
g.alertSuspend:showAlert(lang("createUser_str1"))
elseif b=="sensitive_word"then
g.alertSuspend:showAlert(lang("createUser_str2"))
elseif b=="name_used"then
g.alertSuspend:showAlert(lang("createUser_str3"))
elseif b=="input_length_over"then
g.alertSuspend:showAlert(lang("createUser_2"))
elseif b=="plosgn_num_limit"then
g.alertSuspend:showAlert(lang("createUser_3"))
end
end end)
_R("game/modules/createUser/CreateUserScene",function(...) module(...,_SU"BaseScene",_PS)
HeroSpineSprite=require("game.sprite.spineSprite.HeroSpineSprite")
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")
CreateUserProxy=_RM"createUser.CreateUserProxy"
mainLogin=_RM("login.LoginProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
nvzhuchuchangTX_zi="createUser/nvzhuchuchangTX_zi"
nanzhuchuchangTX_zi="createUser/nanzhuchuchangTX_zi"
dengluxuanjueTX_01="createUser/dengluxuanjueTX_01"
dengluxuanjueTX_02="createUser/dengluxuanjueTX_02"
function ctor(a,b)
super.ctor(a,b)
a.heroIndex=1
a.utid=1
a.proxy=CreateUserProxy:ins()
local c=function()a:_playFightVideo()end
a.proxy:getRandomName(a.heroIndex,c)
end
function _playFightVideo(a)
a:sceneReady()
g.guideUIManager:hideFirstFightUI()
if g.isNewPlayer then
a:dataReady()
a:randomName()
g.stat.sendStat(g.pointConst.POINT_TIAOGUODONGHUA)
else
copyProxy=require("game.modules.copy.CopyProxy"):ins()
copyProxy:playGuideFightVideo(function()
a:dataReady()
a:randomName()
g.stat.sendStat(g.pointConst.POINT_TIAOGUODONGHUA)
end)
end
end
function dataReady(a)
g.assetManager:addSpriteFrameByName("UI_createUser")
a:loadRes()
a.uname=nil
local b="UI_createUser"
if g.isGreenPack then
b="UI_createUser_green"
end
a.panel=g.baseJsonUI:new(b)
a:addWidget(a.panel)
a.Panel_top=a.panel:getUIByName("Panel_top")
a.Panel_position=a.panel:getUIByName("Panel_position")
a.Panel_effect=a.panel:getUIByName("Panel_effect")
a.image_mask1=a.panel:getUIByName("Image_mask1")
a.image_mask2=a.panel:getUIByName("Image_mask2")
a.button_hero1=a.panel:getUIByName("Image_hero1")
a.button_hero2=a.panel:getUIByName("Image_hero2")
a.image_nameBg=a.panel:getUIByName("Image_nameBg")
a.Button_enter=a.panel:getUIByName("Button_enter")
a.Button_dice=a.panel:getUIByName("Button_dice")
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setButtonState()
a:initBgEffect()
a:initInput()
a:setHeroImage()
end
function initBgEffect(a)
local b=EffectSpineSprite:new("xuanjiangchangjing","xuanjiangchangjing")
a.Panel_effect:addChild(b)
b:playAnimation("CHANGJING",true)
end
function loadRes(a)
g.assetManager:loadRes(nvzhuchuchangTX_zi)
g.assetManager:loadRes(nanzhuchuchangTX_zi)
g.assetManager:loadRes(dengluxuanjueTX_01)
g.assetManager:loadRes(dengluxuanjueTX_02)
end
function removeRes(a)
g.assetManager:removeRes(nvzhuchuchangTX_zi)
g.assetManager:removeRes(nanzhuchuchangTX_zi)
g.assetManager:removeRes(dengluxuanjueTX_01)
g.assetManager:removeRes(dengluxuanjueTX_02)
end
function initInput(a)
local b=CCSizeMake(240,50)
local c=CCSizeMake(b.width,b.height)
local d=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a.inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))
a.inputBox:setAnchorPoint(CCPoint(0,0));
a.inputBox:setPlaceHolder(lang("createUser_4"))
a.inputBox:setPlaceholderFontColor(ccc3(0xce,0xba,0xad))
a.inputBox:setFontColor(ccc3(0xff,0xff,0xff))
a.inputBox:setMaxLength(15)
a.inputBox:setInputFlag(kEditBoxInputFlagInitialCapsWord)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(-128)
local e=function()
local b=a.inputBox:getText()
local c=250/2-(10*#b)/2
if c<30 then
c=30
end
if#b==0 then
c=50
end
a.inputBox:setPosition(ccp(c,0))
end
local f=function(a,b)
e()
if a=="began"then
elseif a=="ended"then
elseif a=="changed"then
elseif a=="return"then
end
end
a.inputBox:registerScriptEditBoxHandler(f)
a.image_nameBg:addNode(a.inputBox)
end
function createTabSound(a)
local b={}
b["Image_mask1"]=g.soundConst.SOUND_CREATEUSER_GENDER
b["Image_mask2"]=g.soundConst.SOUND_CREATEUSER_GENDER
b["Button_dice"]=g.soundConst.SOUND_CREATEUSER_DICE
b["Button_enter"]=g.soundConst.SOUND_LOGIN_LOGIN
return b
end
function createHeadEvent(a)
local b={}
b["Image_mask1"]=function()a:clickHero1()end
b["Image_mask2"]=function()a:clickHero2()end
b["Button_dice"]=function()
a:randomName()
end
b["Button_enter"]=function()
if g.loginHash.canCreateUser and tonumber(g.loginHash.canCreateUser)==0 then
g.alertSuspend:showAlert(lang("createUser_5"))
return
end
local b=a.inputBox:getText()
local c=g.stringUtil.utfStrLen(b)
g.stat.sendStat(g.pointConst.POINT_ENTERGAME)
local d=function()
a.Button_enter:setTouchEnabled(false)
a.Button_dice:setTouchEnabled(false)
mainLogin:getUserBeforLogin()
end
if b==nil or b==""then
g.alertSuspend:showAlert(lang("createUser_str4"))
elseif c>15 then
g.alertSuspend:showAlert(lang("createUser_2"))
else
a.proxy:createUser(a.utid,b,d)
end
end
return b
end
function clickHero1(a)
if a.utid==1 then return end
a.heroIndex=1
a.utid=1
a:randomName()
a:setButtonState()
a:setHeroImage()
end
function clickHero2(a)
if a.utid==2 then return end
a.heroIndex=0
a.utid=2
a:randomName()
a:setButtonState()
a:setHeroImage()
end
function setHeroImage(a)
if a.index==a.utid then return end
a.index=a.utid
if a._spineSp then
a._spineSp:dispose()
if a._spineSp:getParent()then
a._spineSp:removeFromParentAndCleanup(true)
end
a._spineSp=nil
end
a:buttonTouchEnabled(false)
local function b()
a._spineSp=HeroSpineSprite:new(1000000+a.utid)
a.Panel_position:addChild(a._spineSp)
a._spineSp:setCompleteCb(function()
a._spineSp:playAnimation(g.spineConst.STAND,true)
end)
a._spineSp:playAnimation(g.spineConst.ENTRY,false)
a:buttonTouchEnabled(true)
end
local c=CCArray:create()
c:addObject(CCDelayTime:create(1/60))
c:addObject(CCCallFunc:create(b))
a:runAction(CCSequence:create(c))
local d=nil
if a.utid==1 then
d=g.databaseManager.currentConfigReader:getCreateUserManSound()
a:createBoyTX()
AudioEngine.playEffectByID(1000018)
UIEffectUtil:delayDoCallback(a.panel,7,function()g.motionManager:shakeScreen(a.panel)end)
end
if a.utid==2 then
d=g.databaseManager.currentConfigReader:getCreateUserWoMenSound()
a:createGirlTX()
AudioEngine.playEffectByID(1000019)
end
if a._effectSoundId then
AudioEngine.stopEffect(a._effectSoundId)
end
local e=math.random(#d)
local f=d[e]
a._effectSoundId=AudioEngine.playEffectByID(f)
end
function createGirlTX(a)
a:removeArmature()
if not g.isGreenPack then
a.armature2_5=UIEffectUtil:playArmature("nvzhuchuchangTX_zi","nvzhuchuchangTX_zi_dongtai",ccp(1004,-139),1,a.Panel_top)
end
a.armature1=UIEffectUtil:playArmature("dengluxuanjueTX_01","dengluxuanjueTX_01",ccp(0,-145),1,a.button_hero2)
a.armature2=UIEffectUtil:playArmatureOnce("dengluxuanjueTX_02","dengluxuanjueTX_02",ccp(0,-145),5,a.button_hero2)
end
function createBoyTX(a)
a:removeArmature()
if not g.isGreenPack then
a.armature1_6=UIEffectUtil:playArmature("nanzhuchuchangTX_zi","nanzhuchuchangTX_zi_dongtai",ccp(1004,-139),1,a.Panel_top)
end
a.armature1=UIEffectUtil:playArmature("dengluxuanjueTX_01","dengluxuanjueTX_01",ccp(0,-145),1,a.button_hero1)
a.armature2=UIEffectUtil:playArmatureOnce("dengluxuanjueTX_02","dengluxuanjueTX_02",ccp(0,-145),5,a.button_hero1)
end
function buttonTouchEnabled(a,b)
a.image_mask1:setTouchEnabled(b)
a.image_mask2:setTouchEnabled(b)
end
function removeArmature(a)
if a.armature1 then
a.armature1:removeFromParentAndCleanup(true)
a.armature1=nil
end
if a.armature1_6 then
a.armature1_6:removeFromParentAndCleanup(true)
a.armature1_6=nil
end
if a.armature2_5 then
a.armature2_5:removeFromParentAndCleanup(true)
a.armature2_5=nil
end
end
function randomName(a)
local b=nil
if a.heroIndex==1 then
b=a.proxy.manNames
else
b=a.proxy.womanNames
end
if#b==0 then
local c=function()a:randomName()end
a.proxy:getRandomName(a.heroIndex,c)
return
end
a.inputBox:setText(b[#b]["name"])
local d=a.inputBox:getText()
local e=a.inputBox:getText()
if e and e==""then
g.alertSuspend:showAlert(lang("createUser_1"))
a.inputBox:setPosition(ccp(50,0))
else
a.inputBox:setPosition(ccp((250/2-(10*#e)/2),0))
end
b[#b]=nil
end
function setButtonState(a)
if a.heroIndex==1 then
a.image_mask1:setVisible(false)
a.image_mask2:setVisible(true)
a.button_hero1:setVisible(true)
a.button_hero2:setVisible(false)
else
a.button_hero1:setVisible(false)
a.button_hero2:setVisible(true)
a.image_mask1:setVisible(true)
a.image_mask2:setVisible(false)
end
end
function dispose(a)
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
if a.inputBox then
a.inputBox:removeFromParentAndCleanup(true)
a.inputBox=nil
end
a:removeRes()
a:removeArmature()
a.proxy=nil
g.assetManager:removeSpriteFrameByName("UI_createUser")
super.dispose(a)
end
function getName(a)return g.sceneNameConst.createUserScene end end)
