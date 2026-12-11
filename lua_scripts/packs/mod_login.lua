local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RU=_P.ru _R("game/modules/login/LoginAgreement2Panel",function(...)module(...,_SU"BasePanel",_PS
)UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",2790,"initPanel",3660)function initComp(a)local b=a.panel:getUIByName(
"Button_confirm")local c=a.panel:getUIByName("Button_cancel")local d=a.panel:getUIByName("Label_title")d:setText(a.initData.
title or lang("ui_2974"))b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)b:setTitleOffsetPosition(ccp(1,2))c:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)c:setTitleOffsetPosition(ccp(1,2))local e={}local f=g.config.screenSize local h
=g.config.logicSSize local i=g.config.designSize local j=CCSize(g.config.fixSize.width,g.config.fixSize.height)e.url=a.
initData.webUrl local k,l,m,n=760,400,180,100 if(g.layerManager.is_need_selfAdaptation_bg)then k=k/g.layerManager.
selfAdaptation_scaleX l=l/g.layerManager.selfAdaptation_scaleX local o=CCEGLView:sharedOpenGLView():getDesignResolutionSize()
local p=(o.width-g.config.fixSize.width/g.layerManager.selfAdaptation_scaleX)/2 local q=(o.height-g.config.fixSize.height/g.
layerManager.selfAdaptation_scaleX)/2 m=p+m/g.layerManager.selfAdaptation_scaleX end e.webW=tostring(k*f.width/h.width)e.webH
=tostring(l*f.height/h.height)e.webPx=tostring((m+(i.width-j.width)/2+(h.width-i.width)/2)*f.width/h.width)if(g.layerManager.
is_need_selfAdaptation_bg)then e.webPy=tostring(n*f.height/h.height)else e.webPy=tostring((n+(i.height-j.height)/2+(h.height-
i.height)/2)*f.height/h.height)end e.showCloseBtn="0"e.showBg="0"g.SDKUtil.openCustomWebView(e)local r={Button_confirm=
function()g.SDKUtil.closeCustomWebView()g.moduleManager.close(a:getName())end,Button_cancel=function()g.SDKUtil.
closeCustomWebView()a:close()end}a.panel:addEvent(r)r={Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK,Button_cancel=g.
soundConst.SOUND_UI_NORMAL_CLICK}a.panel:addTouchBeginSoundMap(r)if a.initData.isShow then b:setVisible(false)c:setPosition(
ccp(0,-251))c:setTitleText(lang("ui_2568"))end end function getName(a)return g.panelNameConst.loginAgreement2Panel end _B(_M,
"clear",221)end)_R("game/modules/login/LoginAgreementPanel",function()return function(...)module(...,seeall("ui.BasePanel"),
package.seeall)local okBoot,BootstrapConfig=pcall(require,"config.BootstrapConfig")if not okBoot or type(BootstrapConfig)~=
"table"then BootstrapConfig={getProtocolStatusKey=function(pid)if pid==nil or pid==""then return"protocolStatus_guest"end
return"protocolStatus"..tostring(pid)end,}end UIEffectUtil=require("ui.UIEffectUtil")function ctor(self,options,data)super.
ctor(self,options)self.initData=data or{}self:loadRes()self:initPanel()end function loadRes(_self)end function removeRes(
_self)end function initPanel(self)self.panel=g.baseJsonUI:new("UI_login_agreement")self:addWidget(self.panel)self:initComp()
self:setBlackBg()end function initComp(self)local confirmBtn=self.panel:getUIByName("Button_confirm")local cancelBtn=self.
panel:getUIByName("Button_cancel")confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)confirmBtn:setTitleOffsetPosition(
ccp(1,2))cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)cancelBtn:setTitleOffsetPosition(ccp(1,2))local agreeInfo=
self.initData.agreeInfo or{}local agreementData=self.initData.agreementData or{}local tb={}local sSize=g.config.screenSize
local lSize=g.config.logicSSize local dSize=g.config.designSize local fSize=CCSize(g.config.fixSize.width,g.config.fixSize.
height)tb.url=agreeInfo.agreeUrl or""local w,h,x,y=760,400,180,100 if g.layerManager.is_need_selfAdaptation_bg then w=w/g.
layerManager.selfAdaptation_scaleX h=h/g.layerManager.selfAdaptation_scaleX local size=CCEGLView:sharedOpenGLView():
getDesignResolutionSize()local half_dis_x=(size.width-g.config.fixSize.width/g.layerManager.selfAdaptation_scaleX)/2 x=
half_dis_x+x/g.layerManager.selfAdaptation_scaleX end tb.webW=tostring(w*sSize.width/lSize.width)tb.webH=tostring(h*sSize.
height/lSize.height)tb.webPx=tostring((x+(dSize.width-fSize.width)/2+(lSize.width-dSize.width)/2)*sSize.width/lSize.width)if
g.layerManager.is_need_selfAdaptation_bg then tb.webPy=tostring(y*sSize.height/lSize.height)else tb.webPy=tostring((y+(dSize.
height-fSize.height)/2+(lSize.height-dSize.height)/2)*sSize.height/lSize.height)end tb.showCloseBtn="0"tb.showBg="0"g.SDKUtil
.openCustomWebView(tb)local tab={Button_confirm=function()local cb=self.initData and self.initData.cb g.SDKUtil.
closeCustomWebView()g.moduleManager.close(self:getName())local pidKey=g.pid or"guest"g.localDataManager:setValue(
BootstrapConfig.getProtocolStatusKey(g.pid),"2")agreementData[pidKey]=agreeInfo.version or"1.0"g.localDataManager:
setValueForSDK(g.localDataConst.agreementData,cjson.encode(agreementData))sendNotification(g.noteConst.LOGIN_USERINFO_REFRESH
)if type(cb)=="function"then cb()end end,Button_cancel=function()g.SDKUtil.closeCustomWebView()local cb=nil if g.platformUtil
:compareVersion(g.pkgVersion or"1.4.999","1.4.967")==1 then cb=self.initData and self.initData.cb local pidKey=g.pid or
"guest"agreementData[pidKey]=agreeInfo.version or"1.0"g.localDataManager:setValueForSDK(g.localDataConst.agreementData,cjson.
encode(agreementData))sendNotification(g.noteConst.LOGIN_USERINFO_REFRESH)g.localDataManager:setValue(BootstrapConfig.
getProtocolStatusKey(g.pid),"1")end self:close()if type(cb)=="function"then cb()end end,}self.panel:addEvent(tab)tab={
Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK,Button_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK,}self.panel:
addTouchBeginSoundMap(tab)if self.initData.isShow then confirmBtn:setVisible(false)cancelBtn:setPosition(ccp(0,-251))
cancelBtn:setTitleText(lang("ui_2568"))end end function getName(_self)return g.panelNameConst.loginAgreementPanel end
function clear(self)self:removeRes()super.clear(self)end end end,true)_R("game/modules/login/LoginBackgroundScene",function(
...)module(...,_SU"BaseScene",_PS)EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")UIEffectUtil=_RU
"UIEffectUtil"RES_CONST={ARM_PATH="main/",COMMON_PATH="common/",lh={{res="Loading11",zorder=4},},login_effect={{res=
"Loading11_effect",zorder=5,anorX=0.5,anorY=0.5},},effect={},cg={},}function ctor(a,b)super.ctor(a,b)a.isGray=0 local c=g.
timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())local d=1585929600 if d==c then a.isGray=1 end a:initScene(b)a:
sceneReady()end function initScene(a,b)a:loadRes()a:initcomp()end function initcomp(a)local b="UI_login_main"if g.isGreenPack
then b="UI_login_main_green"end a.panel=g.baseJsonUI:new(b)a:addWidget(a.panel)a.bgImg=a.panel:getUIByName("Image_bg")a.panel
:getUIByName("Panel_1")g.util:shader(a.panel:getUIByName("Panel_1"),a.isGray,true)a.fixedBg=a.panel:getUIByName(
"Panel_fixedBg")a.panel_CG=a.panel:getUIByName("Panel_CGTX1")a.QAserverBtn=a.panel:getUIByName("Button_QAserver")a.
QAserverBtn:setVisible(false)a.agreementBtn=a.panel:getUIByName("Button_agreement")a.agreementBtn:setVisible(false)a.
childrenBtn=a.panel:getUIByName("Button_children")a.childrenBtn:setVisible(false)a.img_agreement_bg=a.panel:getUIByName(
"Image_yes_bg")a.img_agreement_bg:setVisible(false)local c=a.panel:getUIByName("Button_changeAccount")a:addSceneTX()local d=a
.panel:getUIByName("Label_version")if g.openTest then d:setVisible(false)end local e=g.config.fixSize.width local f=g.config.
fixSize.height a.unZipObbLabel=Label:create()a.unZipObbLabel:setPosition(ccp(e/2,300))a.unZipObbLabel:setFontSize(20)a.
unZipObbLabel:setText(lang("translate_847"))a.panel:addChild(a.unZipObbLabel)regNotification(
"login_unzip_google_obb_tips_close",a.showTips,a)c:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.image_18=a.panel:
getUIByName("Image_18+")a.image_18:setVisible(not g.SDKUtil.getAppleReviewState())a.image_4=a.panel:getUIByName("Image_4")a.
image_4:setVisible(g.isGreenPack)end _B(_M,"showBtn",3415)function showTips(a)a.unZipObbLabel:setVisible(false)end function
getName(a)return g.sceneNameConst.loginBackgroundScene end function clear(a)removeNotification(
"login_unzip_google_obb_tips_close",a)a:removeRes()super.clear(a)end function loadRes(a)local b=RES_CONST.ARM_PATH local c=
RES_CONST.COMMON_PATH g.assetManager:loadRes("common/loadingjiemianTX_wenzi")g.assetManager:loadRes(
"common/loginTX_5yearslogo")for d,e in ipairs(RES_CONST.login_effect)do g.assetManager:loadRes(string.format("%s%s",c,e.res))
end for f,h in ipairs(RES_CONST.effect)do g.assetManager:loadRes(string.format("%s%s",b,h.res))end for i,j in ipairs(
RES_CONST.cg)do g.assetManager:loadRes(string.format("%s%s",b,j.res))end end function removeRes(a)local b=RES_CONST.ARM_PATH
local c=RES_CONST.COMMON_PATH g.assetManager:removeRes("common/loadingjiemianTX_wenzi")g.assetManager:removeRes(
"common/loginTX_5yearslogo")for d,e in ipairs(RES_CONST.login_effect)do g.assetManager:removeRes(string.format("%s%s",c,e.res
))end for f,h in ipairs(RES_CONST.effect)do g.assetManager:removeRes(string.format("%s%s",b,h.res))end for i,j in ipairs(
RES_CONST.cg)do g.assetManager:removeRes(string.format("%s%s",b,j.res))end end function addSceneTX(a)a.spineSprite={}local b
for c,d in ipairs(RES_CONST.lh)do local e=EffectSpineSprite:new(d.res,d.res)e:setPosition(ccp(0,0))a.fixedBg:addChild(e,d.
zorder or 0)e:setGray(a.isGray)e:playAnimation("LIHUI",true)table.insert(a.spineSprite,e)end for f,h in ipairs(RES_CONST.
login_effect)do local i=UIEffectUtil:playArmature(h.res,h.res,ccp(h.anorX or 0,h.anorY or 0),1,a.fixedBg,h.zorder or 0)g.util
:shader(i,a.isGray,true)end for j,k in ipairs(RES_CONST.effect)do local l=UIEffectUtil:playArmature(k.res,k.res,ccp(0,0),1,a.
fixedBg,k.zorder or 0)g.util:shader(l,a.isGray,true)end for m,n in ipairs(RES_CONST.cg)do local o=UIEffectUtil:playArmature(n
.res,n.res,ccp(0,0),1,a.panel_CG,n.zorder or 0)g.util:shader(o,a.isGray,true)end local p=g.resPathConst.PublicSource..
"big/big_bg_loading4.png"a.bg3=ImageView:create()a.bg3:setAnchorPoint(CCPoint(0.5,0.5));a.bg3:loadTexture(p)a.panel_CG:
addChild(a.bg3)a.logoArm=CCArmature:create("loadingjiemianTX_wenzi")b=a.logoArm:getAnimation()b:play("loadingjiemianTX_wenzi"
)a.logoArm:setVisible(not g.SDKUtil.getAppleReviewState())a.panel:addNode(a.logoArm)a.logoArm:setScale(0.64)a.logoArm:
setPosition(ccp(588,530))g.util:shader(a.logoArm,a.isGray,true)a.panel_5year=a.panel:getUIByName("Panel_5years_LOGO")a.
logoYear=CCArmature:create("loginTX_5yearslogo")b=a.logoYear:getAnimation()b:play("loginTX_5yearslogo")a.panel_5year:addNode(
a.logoYear)a.panel_5year:setVisible(false)end function dispose(a)for b,c in ipairs(a.spineSprite)do c:dispose()end super.
dispose(a)end end)_R("game/modules/login/LoginConnectHintPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)function ctor(self,options,data)super.ctor(self,options)self.initData=data self:initPanel()end
function initPanel(self)self.panel=g.baseJsonUI:new("UI_login_connectHintPanel")self:addWidget(self.panel)self:initComp()end
function initComp(self)self.panel:getUIByName("Label_show4"):setText(lang("net_ts_1"))self.panel:getUIByName("Label_show"):
setText(lang("net_ts_2"))self.panel:getUIByName("Label_show2"):setText(lang("net_ts_3"))self.panel:getUIByName("Label_show3")
:setText(lang("net_ts_4"))local confirmBtn=self.panel:getUIByName("Button_confirm")local tab={Button_confirm=function()self:
confirmHandler()end}self.panel:addEvent(tab)tab={Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK,}self.panel:
addTouchBeginSoundMap(tab)end function confirmHandler(self)local callback=self.initData and self.initData.confirmCB self:
close()if callback then callback()end end function getName(self)return g.panelNameConst.loginConnectHintPanel end function
clear(self)super.clear(self)end end end,true)_R("game/modules/login/LoginDownloadHintPanel",function(...)module(...,_SU
"BasePanel",_PS)_B(_M,"ctor",2790)function initPanel(a)a.panel=g.baseJsonUI:new("UI_login_downloadHint")a:addWidget(a.panel)a
:initComp()end function initComp(a)local b=a.panel:getUIByName("Button_cancel")local c=a.panel:getUIByName("Button_confirm")
local d=a.panel:getUIByName("Label_title")local e=a.panel:getUIByName("Label_des")local f=a.panel:getUIByName("Label_hotfix")
d:setText("Tải gói tài nguyên")e:setText(
"Tải gói tài nguyên, trải nghiệm hoàn chỉnh nội dung trò chơi hoàn chỉnh")f:setText(string.format(
"Kích thước: %.2fMB",a.initData.size/1024))b:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)c:enableTitleStroke(ccc3(0x82,
0x3d,0x0f),1,true)c:setTitleText("Tiếp tục")b:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_ENDED then BTUtil:
exitNow()end end)c:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then a.initData.cb()end end)end function
getName(a)return g.panelNameConst.loginDownloadHintPanel end _B(_M,"clear",221)end)_R("game/modules/login/LoginDownloadScene"
,function(...)module(...,_SM"login.LoginBackgroundScene",_PS)CustomProgressBar=_RU"progressBar.CustomProgressBar"
EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")RES_CONST={ARM_PATH="main/",COMMON_PATH="common/",
PROGRESS_BAR_ARM="loadingjindutiaoTX",PROGRESS_LIGHT_ARM="loadingjindutiaoTX_guangbiao",SCENE_UP_ARM="loadingjiemian3TX_up",
SCENE_DOWN_ARM="loadingjiemian3TX_down",SPINE_ARM="loadingjiemianTX_zhaoyundenglu",LOGO_ARM="loadingjiemianTX_wenzi",}_B(_M,
"ctor",944)function initScene(a,b)a.initData=b a:loadRes()a:initComp()regNotification(g.noteConst.LOGIN_DOWN_ON_PROGRESS,a.
onDownProgress,a)end function initComp(a)a.panel=g.baseJsonUI:new("UI_login_download")a:addWidget(a.panel)a.downloadInfo=a.
panel:getUIByName("Label_downloadInfo")a.fileProgressLab=a.panel:getUIByName("Label_fileProgress")a._progressImg=a.panel:
getUIByName("Image_progressBg")a.bgImg=a.panel:getUIByName("Image_bg")a.fixedBg=a.panel:getUIByName("Panel_fixedBg")a.
versionLab=a.panel:getUIByName("Label_version")a.panel_CG=a.panel:getUIByName("Panel_CGTX1")a:addProgressArm()a:addSceneTX()g
.util.addLabelStrokeHex(a.downloadInfo,"000000",1)g.util.addLabelStrokeHex(a.fileProgressLab,"000000",1)end function getName(
a)return g.sceneNameConst.loginDownloadScene end function onDownProgress(a,b)local c=b.data if c.type==1 then local d=a.
initData.totalSize a.bar:setPercent(c.size/d*100)a.fileProgressLab:setText(string.format("%.2fM/%.2fM",c.size/1024,d/1024))
elseif c.type==2 then a.downloadInfo:setText(string.format(lang("login_2"),c.version))else a.downloadInfo:setText(lang(
"login_3"))end end function clear(a)a.bar:dispose()a:removeRes()removeNotification(g.noteConst.LOGIN_DOWN_ON_PROGRESS,a)super
.clear(a)end function addProgressArm(a)local b a._progressBarArm=CCArmature:create(RES_CONST.PROGRESS_BAR_ARM)b=a.
_progressBarArm:getAnimation()b:play(RES_CONST.PROGRESS_BAR_ARM)a._progressBar=Layout:create()a._progressBar:setTouchEnabled(
false)a._progressBar:addNode(a._progressBarArm)a._lightImgArm=CCArmature:create(RES_CONST.PROGRESS_LIGHT_ARM)b=a._lightImgArm
:getAnimation()b:play(RES_CONST.PROGRESS_LIGHT_ARM)a._lightImg=Layout:create()a._lightImg:setTouchEnabled(false)a._lightImg:
addNode(a._lightImgArm)a._lightImgArm:setPosition(ccp(-10,0))a.bar=CustomProgressBar:new(a._progressBar,a._lightImg,700,25)a.
bar:setPosition(ccp(-350,-13))a._progressImg:addChild(a.bar)end function loadRes(a)super.loadRes(a)local b=RES_CONST.
COMMON_PATH g.assetManager:loadRes(string.format("%s%s",b,RES_CONST.PROGRESS_BAR_ARM))g.assetManager:loadRes(string.format(
"%s%s",b,RES_CONST.PROGRESS_LIGHT_ARM))end function removeRes(a)super.removeRes(a)local b=RES_CONST.COMMON_PATH g.
assetManager:removeRes(string.format("%s%s",b,RES_CONST.PROGRESS_BAR_ARM))g.assetManager:removeRes(string.format("%s%s",b,
RES_CONST.PROGRESS_LIGHT_ARM))end end)_R("game/modules/login/LoginIdentificationPanel",function(...)module(...,_SU"BasePanel"
,_PS)_B(_M,"ctor",2790)function initPanel(a)a.panel=g.baseJsonUI:new("UI_login_realname")a:addWidget(a.panel)a:initComp()a:
setBlackBg()end function initComp(a)local b=a.panel:getUIByName("Button_go")local c={Button_go=function()g.SDKUtil.
verifyIdentity()end,Button_close=function()a:close()end,}a.panel:addEvent(c)c={Button_go=g.soundConst.SOUND_UI_NORMAL_CLICK,
Button_close=g.soundConst.SOUND_UI_NORMAL_CLICK,}a.panel:addTouchBeginSoundMap(c)end function getName(a)return g.
panelNameConst.loginIdentificationPanel end _B(_M,"clear",221)end)_R("game/modules/login/LoginInitDataProxy",function(...
)module(...,_SC"BaseProxy",_PS)_B(_M,"ctor",223)_B(_M,"ins",951)function essentialData(a)return{g.mainData.userdata,g.
mainData.openSwitchData}end end)_R("game/modules/login/LoginLoginPanel",function()return function(...)module(...,_SU
"BasePanel",_PS)local okBoot,BootstrapConfig=pcall(require,"config.BootstrapConfig")if not okBoot or type(BootstrapConfig)~=
"table"then BootstrapConfig={DEFAULT_FONT_NAME="FZY4JW--GB1-0.ttf",getDefaultFontName=function()return"FZY4JW--GB1-0.ttf"end,
getDefaultPid=function()return"636df6782106606d"end,getHttpBaseUrl=function()return"http://127.0.0.1:8080"end,}end LoginProxy
=_RM("login.LoginProxy"):ins()INPUTBOXCONST1={w=340,h=40}_B(_M,"ctor",2049)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_login_login")a:addWidget(a.panel)a:initComp()end function initComp(a)local b=a.panel:getUIByName("Button_register")local
c=a.panel:getUIByName("Button_login")local d=a.panel:getUIByName("Image_idBg")local e=a.panel:getUIByName("Image_passwordBg")
b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)c:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)local f=""if g.pid~=nil and g
.pid~=0 and tostring(g.pid)~=""then f=tostring(g.pid)elseif rawget(_G,"__KESTREL_AUTH_CLEARED__")~=true then f=BootstrapConfig.getDefaultPid()end local h=CCSizeMake(
INPUTBOXCONST1.w,INPUTBOXCONST1.h)local i=string.format("%schat_inputBg.png",g.resPathConst.UI_CHAT)a.idInputField=CCEditBox:
create(h,CCScale9Sprite:create(i,CCRect(0,0,4,4),CCRect(1,1,2,2)))a.idInputField:setPlaceHolder(lang("login_5"))a.
idInputField:setText(f)a.idInputField:setFont(BootstrapConfig.getDefaultFontName(),24)a.idInputField:setMaxLength(64)a.
idInputField:setInputMode(kEditBoxInputModeSingleLine)a.idInputField:setReturnType(kKeyboardReturnTypeSend)d:addNode(a.
idInputField)a.idInputField:setTouchPriority(a:getTouchPriority())a.idInputField:setAnchorPoint(ccp(0.5,0.5))a.idInputField:
setPosition(0,0)a.passwardInputField=CCEditBox:create(h,CCScale9Sprite:create(i,CCRect(0,0,4,4),CCRect(1,1,2,2)))a.
passwardInputField:setPlaceHolder(lang("login_6"))a.passwardInputField:setText("")a.passwardInputField:setFont(
BootstrapConfig.getDefaultFontName(),24)a.passwardInputField:setMaxLength(64)a.passwardInputField:setInputMode(
kEditBoxInputModeSingleLine)a.passwardInputField:setReturnType(kKeyboardReturnTypeSend)a.passwardInputField:setInputFlag(
kEditBoxInputFlagPassword)e:addNode(a.passwardInputField)a.passwardInputField:setTouchPriority(a:getTouchPriority())a.
passwardInputField:setAnchorPoint(ccp(0.5,0.5))a.passwardInputField:setPosition(0,0)local j={Button_login=function()a:
loginHandler(false)end,Button_register=function()a:loginHandler(true)end,}a.panel:addEvent(j)j={Button_login=g.soundConst.
SOUND_UI_NORMAL_CLICK,Button_register=g.soundConst.SOUND_UI_NORMAL_CLICK,}a.panel:addTouchBeginSoundMap(j)end function
loginHandler(a,b)local c=tostring(a.idInputField:getText()or""):gsub("^%s+",""):gsub("%s+$","")local d=tostring(a.passwardInputField:getText()or"")if c~=""and d~=""and g.http and type(g.http.post)=="function"then local e=b and(BootstrapConfig.getHttpBaseUrl().."/api/login/register")or(BootstrapConfig.getHttpBaseUrl().."/api/login/auth/account")local postParams={username=c,password=d,u=c}local signFn=rawget(_G,"__KESTREL_SIGN_ACCOUNT_AUTH__")if not b and type(signFn)=="function"then local okS,sig,pwMd5,gameId,ts=pcall(signFn,c,d)if okS and type(sig)=="string"and sig~=""then postParams.p=pwMd5;postParams.sig=sig;postParams.gameID=gameId;postParams.timestamp=ts;postParams.ver="v2.0"end end local f=function(respStr)if cjson and type(cjson.decode)=="function"and type(respStr)=="string"and respStr~=""then local okJ,resp=pcall(cjson.decode,respStr)if okJ and type(resp)=="table"then local rc=tostring(resp.returnCode or"")local en=tostring(resp.errornu or"")local resolvedPid=resp.pid or resp.uid or resp.userID if(en=="0"or rc=="1"or rc=="2")and resolvedPid~=nil and tostring(resolvedPid)~=""then local pidStr=tostring(resolvedPid)local tokStr=tostring(resp.sessionID or resp.token or g.token or"")local usrStr=tostring(resp.accountName or c or pidStr)g.sdkLoginData=resp;g.token=tokStr;g.loginHash=nil if g.SDKUtil and type(g.SDKUtil.syncAuthSession)=="function"then g.SDKUtil.syncAuthSession(pidStr,tokStr,usrStr)end LoginProxy:setTestAccount(pidStr,tokStr,usrStr)return elseif resp.errordesc or resp.message then g.tipsManager:showTextTips(tostring(resp.errordesc or resp.message))return end end end LoginProxy:setTestAccount(c)end local h=function()LoginProxy:setTestAccount(c)end g.http:post(e,postParams,f,h,{isShowLoading=true})return end LoginProxy:setTestAccount(c)end function setTouchPriorityForSelf(a,b)super.
setTouchPriorityForSelf(a,b)a.idInputField:setTouchPriority(b)a.passwardInputField:setTouchPriority(b)end function getName(a)
return g.panelNameConst.loginLoginPanel end _B(_M,"clear",221)end end,true)_R("game/modules/login/LoginLoginedServerItem",
function()return function(...)module(...,_SU"BaseListViewCell",_PS)local okBoot,BootstrapConfig=pcall(require,
"config.BootstrapConfig")if not okBoot or type(BootstrapConfig)~="table"then BootstrapConfig={buildCobaltServerEntry=function
(a)a=a or{}return{groupid=tostring(a.groupid or"2900161"),group="game"..tostring(a.groupid or"2900161"),name=tostring(a.name
or a.groupid or"S161.Võ Xương"),host="127.0.0.1",port=8160,status=1,hot=1,}end,}end LoginProxy=_RM("login.LoginProxy"):
ins()function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_login_loginedServerItem")a:addChild(a.panel)a.serverName=a
.panel:getUIByName("Label_serverName")a.name=a.panel:getUIByName("Label_name")a.level=a.panel:getUIByName("Label_level")a.
serverBtn=a.panel:getUIByName("Button_server")g.util.addLabelStrokeHex(a.serverName,"000000",1)g.util.addLabelStrokeHex(a.
name,"000000",1)g.util.addLabelStrokeHex(a.level,"000000",1)end function setData(a,b)super.setData(a,b)if type(b)~="table"
then return end a.serverData=LoginProxy:getServerDataById(b.groupid)or BootstrapConfig.buildCobaltServerEntry({groupid=b.
groupid,name=b.groupname or tostring(b.groupid or""),})a.serverName:setText(tostring(a.serverData.name or""))pcall(function()
if a.serverName:getPositionX()<20 and a.serverName:getPositionX()>-40 then a.serverName:setPositionX(18)end end)a.name:
setText(tostring(b.uname or""))a.level:setText(string.format(lang("login_4"),tonumber(b.level)or 1))local c=ccc3(g.
qualityColourConst.getColourByQualityId(b.quality or 1))a.name:setColor(c)a.level:setColor(c)a.serverBtn:
addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then LoginProxy:setServer(a.serverData)g.moduleManager.close(g.
panelNameConst.loginServerNewPanel)end end)end end end,true)_R("game/modules/login/LoginNoticePanel",function()return
function(...)module(...,seeall("ui.BasePanel"),package.seeall)local okBoot,BootstrapConfig=pcall(require,
"config.BootstrapConfig")if not okBoot or type(BootstrapConfig)~="table"then BootstrapConfig={getSuperNoticeHtmlUrl=function(
gid)return"http://127.0.0.1:8080/phone/supernotice?action=get&returntype=tpl&format=html&serverKey="..tostring(gid or
"2900161")end,}end UIEffectUtil=require("ui.UIEffectUtil")function ctor(self,options,data)super.ctor(self,options)self.
initData=data self:loadRes()self:initPanel()end function loadRes(_self)end function removeRes(_self)end function initPanel(
self)self.panel=g.baseJsonUI:new("UI_login_notice")self.paneldi=self.panel:getUIByName("Panel_33")self:addWidget(self.panel)
self:initComp()self:setBlackBg()self:shaderdi()end function shaderdi(self)self.isGray=0 local serverTime=g.timeUtil:
getToday0AmTimeStamp(g.timeManager:getServerTime())local time44=1585929600 if time44==serverTime then self.isGray=1 end g.
util:shader(self.paneldi,self.isGray,true)end function initComp(self)local confirmBtn=self.panel:getUIByName("Button_confirm"
)confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)confirmBtn:setTitleOffsetPosition(ccp(1,2))local tb={}local sSize=g
.config.screenSize local lSize=g.config.logicSSize local dSize=g.config.designSize local fSize=CCSize(g.config.fixSize.width,
g.config.fixSize.height)tb.url=g.SDKUtil.getSuperNoticeURL()or BootstrapConfig.getSuperNoticeHtmlUrl(g.server and g.server.
groupid)local w,h,x,y=840,470,148,75-21 if g.layerManager.is_need_selfAdaptation_bg then w=w/g.layerManager.
selfAdaptation_scaleX h=h/g.layerManager.selfAdaptation_scaleX local size=CCEGLView:sharedOpenGLView():
getDesignResolutionSize()local half_dis_x=(size.width-g.config.fixSize.width/g.layerManager.selfAdaptation_scaleX)/2 x=
half_dis_x+x/g.layerManager.selfAdaptation_scaleX end tb.webW=tostring(w*sSize.width/lSize.width)tb.webH=tostring(h*sSize.
height/lSize.height)tb.webPx=tostring((x+(dSize.width-fSize.width)/2+(lSize.width-dSize.width)/2)*sSize.width/lSize.width)if
g.layerManager.is_need_selfAdaptation_bg then tb.webPy=tostring(y*sSize.height/lSize.height)else tb.webPy=tostring((y+(dSize.
height-fSize.height)/2+(lSize.height-dSize.height)/2)*sSize.height/lSize.height)end tb.showCloseBtn="0"tb.showBg="0"g.SDKUtil
.openCustomWebView(tb)pcall(function()local sc=CCDirector:sharedDirector():getRunningScene()local hasWeb=sc and sc.
getChildByName and sc:getChildByName("__ZYWebViewOverlay__")~=nil if not hasWeb and self.paneldi and not self.paneldi:
getChildByName("__DesktopNoticeSV__")then local svW=790 local svH=400 local sv=ScrollView:create()sv:setName(
"__DesktopNoticeSV__")sv:setSize(CCSize(svW,svH))sv:setPosition(ccp(173,118))sv:setDirection(SCROLLVIEW_DIR_VERTICAL)sv:
setTouchEnabled(true)local noticeTxt=
"CHÀO MỪNG CHÚA CÔNG ĐẾN VỚI OMG 3Q!\n\n1. Máy chủ S161.Võ Xương & S162.Tương Dương đang hoạt động ổn định.\n2. Đăng nhập mỗi ngày nhận Nguyên Bảo, Thể Lực, Tinh Lực và phúc lợi VIP.\n3. Toàn bộ tính năng Phó Bản, Đấu Trường, Tháp Thí Luyện, Diệt Phỉ, Trân Bảo Các và Cỗ Máy Thời Gian đã sẵn sàng.\n\nChúc Chúa Công chinh phạt Tam Quốc bách chiến bách thắng!"
local lbl=CCLabelTTF:create(noticeTxt,"UTM-Cafeta.ttf",23,CCSize(svW-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
lbl:setColor(ccc3(0x52,0x2b,0x14))local lSz=lbl:getContentSize()local inH=math.max(svH,lSz.height+20)sv:
setInnerContainerSize(CCSize(svW,inH))lbl:setAnchorPoint(ccp(0,1))lbl:setPosition(ccp(10,inH-6))sv:addNode(lbl)self.paneldi:
addChild(sv)end end)local tab={Button_confirm=function()local cb=self.initData and self.initData.cb g.SDKUtil.
closeCustomWebView()g.moduleManager.close(self:getName())if type(cb)=="function"then cb()end end,}self.panel:addEvent(tab)tab
={Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK,}self.panel:addTouchBeginSoundMap(tab)end function getName(_self)return g
.panelNameConst.loginNoticePanel end function clear(self)self:removeRes()super.clear(self)end end end,true)_R(
"game/modules/login/LoginPackCGuidePanel",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",2790)function initPanel(a)a
.panel=g.baseJsonUI:new("UI_login_download_guide")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true,true)end function
initComp(a)local b=a.panel:getUIByName("Button_download")local c=a.panel:getUIByName("Button_forget_password")b:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)b:setTitleOffsetPosition(ccp(1,2))c:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,
true)c:setTitleOffsetPosition(ccp(1,2))local d={}d.Button_download=function()local a=
"https://itunes.apple.com/cn/app/fang-kai-na-san-guo2-fang/id1175991050?mt=8"g.SDKUtil.openUrl(a)end d.Button_forget_password
=function()g.SDKUtil.enterUserCenter()end a.panel:addEvent(d)d={}d.Button_download=g.soundConst.SOUND_UI_NORMAL_CLICK d.
Button_forget_password=g.soundConst.SOUND_UI_NORMAL_CLICK a.panel:addTouchBeginSoundMap(d)end function getName(a)return g.
panelNameConst.loginPackCGuidePanel end _B(_M,"clear",221)end)_R("game/modules/login/LoginProxy",function()return function(
...)module(...,_SC"BaseProxy",_PS)local okBoot,BootstrapConfig=pcall(require,"config.BootstrapConfig")if not okBoot or type(
BootstrapConfig)~="table"then BootstrapConfig={DEFAULT_PACKAGE_VERSION="1.0.34",DEFAULT_SCRIPT_VERSION="1.0.1194",
isDesktopRuntime=function()return true end,isDevFallbackEnabled=function()return true end,shouldAlwaysInjectLocalServer=
function()return false end,getRelayHost=function()return"127.0.0.1"end,getRelayPort=function()return 8160 end,
getDefaultGroupId=function()return"2900161"end,getDefaultPid=function()return"636df6782106606d"end,getDefaultToken=function()
return"SID_local_dev_session_0001"end,getProtocolStatusKey=function(a)return"protocolStatus"..tostring(a or"")end,
getSimulationHashUrl=function()return"http://127.0.0.1:8080/phone/gethash"end,buildCobaltServerEntry=function(a)a=a or{}local
b=tostring(a.groupid or"2900161")return{groupid=b,group="game"..b,name=a.name or"S161.Võ Xương (127.0.0.1)",host=a.host or
"127.0.0.1",port=tonumber(a.port)or 8160,status=1,hot=1,new=1,tj=1,show=1,isRecall=0,serverIndex=161,openDateTime=1541469600,
mergeServerTime=0,openPrize=0,offset="-420",}end,buildCobaltServerEntries=function()return{{groupid="2900161",group=
"game2900161",name="S161.Võ Xương (127.0.0.1)",host="127.0.0.1",port=8160,status=1,hot=1,new=1,tj=1,show=1,isRecall=0,
serverIndex=161,openDateTime=1541469600,mergeServerTime=0,openPrize=0,offset="-420",}}end,buildFallbackNoticeData=function()
return{desc="",url="",open=0}end,buildFallbackLoginData=function(a)local b=tostring((a~=nil and a~=""and a~=0)and a or
"636df6782106606d")return{errornu="0",errordesc="OK(1-0)",uid=b,pid=b,qid=b,token="SID_local_dev_session_0001",newuser=0,
recallOk=0}end,buildFallbackLoginHash=function(a,b,c,d)local e=tostring((a and a.groupid)or"2900161")local f=tostring((b~=nil
and b~=""and b~=0)and b or"636df6782106606d")return{AMF=3,b_fightLog=1,canCreateUser=1,canPay=1,errordesc="OK",errornu="0",
feignRoleId="343942",hash="ca3af86a8dfe60e3a0893e4c0597f003",host=(a and a.host)or"127.0.0.1",port=tonumber(a and a.port)or
8160,mergeServerTime=0,offset="-420",openDateTime="2018-11-06-09-00-00",pid=f,plname=tostring(d or"vngandroid"),plosgn=2,
ptype=0,qid=f,serverID=(a and a.group)or("game"..e),timestamp=os.time(),uuid=tostring(c or"WIN64-AXMOL-LOCAL-0001"),}end,}end
LoginInitDataProxy=_RM("login.LoginInitDataProxy"):ins()APPLICATION=require("system.Application"):ins()local function
_safeJsonDecode(a)if type(a)=="table"then return a end if type(a)~="string"or a==""then return nil end if cjson and type(
cjson.decode)=="function"then local b,c=pcall(cjson.decode,a)if b and type(c)=="table"then return c end end return nil end
_B(_M,"ins",951,"ctor",1013)function init(a)g.network:regPushCallback("re.userLogin.otherDeviceLogin",function(b)a:
onOtherDeviceLogin(b)end,{})end function onOtherDeviceLogin(a,b)a._is_otherDeviceLogin=true end function SDKinit(a)math.
randomseed(os.time())local b=function()a:onSDKinit()end g.SDKUtil.init(b)end function getAppleReview(a,b)if g.isSDK then
local c=function(c)if type(c)=="table"and tostring(c.errornu)=="0"then g.isAppleReview=(tonumber(c.applereview)==1)b()elseif
BootstrapConfig.isDevFallbackEnabled()then Logger.showTrace(
"[Bootstrap] /phone/applereview offline in dev mode; defaulting isAppleReview=false")g.isAppleReview=false b()else local d=
function()a:getAppleReview(b)end if g.config.currentOS=="ios"then g.moduleManager.open(g.panelNameConst.loginConnectHintPanel
,{confirmCB=d})else g.alertManager:showConfirmAlert(nil,c and c.errordesc or"",lang("login_7"),d)end end end g.SDKUtil.
getAppleReview(c)else g.isAppleReview=false b()end end function onSDKinit(a)g.bLogoutRestart=true g.moduleManager.open(g.
sceneNameConst.loginBackgroundScene)local b=function()a:onGetAppleReview()if g.SDKUtil.getAppleReviewState()then require(
"system.NetworkUtil").TIME_OUT=30 end end a:getAppleReview(b)end function onGetAppleReview(a)g.pid=g_protect.pid g.recallOk=
g_protect.recallOk g.sdkLoginData=g_protect.sdkLoginData g.token=g_protect.token g_protect.pid=nil g_protect.recallOk=nil
g_protect.sdkLoginData=nil g_protect.token=nil a._loginedServerList={}local b=g.localDataManager:getString(g.localDataConst.
serverGroupIds)local c=_safeJsonDecode(b)if type(c)=="table"then a._defaultServer=c else a._defaultServer={}end
CCNotificationCenter:sharedNotificationCenter():registerScriptObserver(nil,function(...)sendNotification(g.noteConst.
NOTE_ENTER_BACKGROUND)end,"my_event_goto_background")regNotification(g.noteConst.NOTE_ENTER_BACKGROUND,a.onEnterBackground,a)
CCNotificationCenter:sharedNotificationCenter():registerScriptObserver(nil,function(...)sendNotification(g.noteConst.
NOTE_BACKTO_GAME)end,"my_event_backto_game")local d=function()local b=function()a:onDataReady()end a:getServerList(b)end a:
checkGameVersion(d)end function onEnterBackground(a)g.SDKUtil.pause()end function platformLogin(a,b)g.token=g.token or
BootstrapConfig.getDefaultToken()if g.isQASimulation and type(g.QAtestData)=="table"then g.pid=g.QAtestData.pid g.recallOk=0
if b then b()end return end if g.isSDK then if g.pid and g.pid~=""and g.pid~=0 then a:getLoginedServerInfo(b)else local c=
function(c)if type(c)=="table"and tostring(c.errornu)=="0"then g.sdkLoginData=c g.pid=c.uid or c.pid g.recallOk=tonumber(c.
recallOk)or 0 g.token=c.token or c.sessionID or BootstrapConfig.getDefaultToken()g.loginHash=nil if g.SDKUtil and type(g.SDKUtil.syncAuthSession)=="function"and g.pid then g.SDKUtil.syncAuthSession(tostring(g.pid),tostring(g.token or""),tostring(c.accountName or c.username or g.pid))end g.protocolStatus=c.protocolStatus if g.
protocolStatus=="1"or g.protocolStatus=="2"then g.localDataManager:setValue(BootstrapConfig.getProtocolStatusKey(g.pid),g.
protocolStatus)end if g.config.currentOS=="ios"and(not g.SDKUtil.getAppleReviewState())then g.SDKUtil.showToolBar()end a:
getLoginedServerInfo(b)elseif BootstrapConfig.isDevFallbackEnabled()then Logger.showTrace(
"[Bootstrap] SDK login offline in dev mode; seeding local cobalt-relay dev session")local d=BootstrapConfig.
buildFallbackLoginData(a:getTestAccount())g.sdkLoginData=d g.pid=d.uid g.recallOk=0 g.token=d.token a:getLoginedServerInfo(b)
end end g.SDKUtil.login(c)end else if rawget(_G,"__KESTREL_AUTH_CLEARED__")==true and(g.pid==nil or g.pid==0 or g.pid=="")then g.moduleManager.open(g.panelNameConst.loginLoginPanel)if b then b()end return end local d=a:getTestAccount()if d==nil or d==0 or d==""then d=BootstrapConfig.getDefaultPid()end g.sdkLoginData=BootstrapConfig.buildFallbackLoginData(d)g.pid=d g.recallOk=0 if g.SDKUtil and type(g.SDKUtil.syncAuthSession)=="function"and d then g.SDKUtil.syncAuthSession(tostring(d),tostring(g.token or(g.sdkLoginData and g.sdkLoginData.token)or""),tostring(d))end if b then b()end end end function
checkGameVersion(a,b)if g.isRefresh then APPLICATION:startCheckAndUpdate(b)else if type(g.pkgVer)=="table"then g.pkgVersion=g
.pkgVer.package or BootstrapConfig.DEFAULT_PACKAGE_VERSION g.scrVersion=g.pkgVer.script or BootstrapConfig.
DEFAULT_SCRIPT_VERSION else g.pkgVersion=g.pkgVersion or BootstrapConfig.DEFAULT_PACKAGE_VERSION g.scrVersion=g.scrVersion or
BootstrapConfig.DEFAULT_SCRIPT_VERSION end b()end end function _applyServerListState(a,b,c)local d={}for e,f in ipairs(b)do f
.port=tonumber(f.port)or BootstrapConfig.getRelayPort()f.isRecall=tonumber(f.isRecall)or 0 if f.isRecall==1 then table.
insert(d,f)end end if BootstrapConfig.shouldAlwaysInjectLocalServer()then local h=false for i,j in ipairs(b)do if j.host==
"127.0.0.1"or j.host=="localhost"then h=true break end end if not h then local k=BootstrapConfig.buildCobaltServerEntries()
for l=#k,1,-1 do table.insert(b,1,k[l])end end end a._serverList=b a._returnServerList=d a._normalServerList=b a.
_normalServerListAll=nil a._normalServerListRe=nil g.noticeData=type(c)=="table"and c or BootstrapConfig.
buildFallbackNoticeData()end function getServerList(a,b)if g.isSDK then local c=function(c)local d=type(c)=="table"and type(c
.root)=="table"and type(c.root.item)=="table"and c.root.item or nil if type(c)=="table"and tostring(c.errornu)=="0"and d and#
d>0 then local e={}local f=#d for h=1,f do e[h]=d[f+1-h]end a:_applyServerListState(e,c.root.notice)if b then b()end elseif BootstrapConfig
.isDevFallbackEnabled()then Logger.showTrace(
"[Bootstrap] Remote /phone/serverlist unavailable or empty; injecting local cobalt-relay (127.0.0.1) fallback")local i=
BootstrapConfig.buildCobaltServerEntries()local j=(type(c)=="table"and type(c.root)=="table"and c.root.notice)or
BootstrapConfig.buildFallbackNoticeData()a:_applyServerListState(i,j)if b then b()end else local k=function()a:getServerList(b)end g.
alertManager:showConfirmAlert(nil,c and c.errordesc or"",lang("login_7"),k)end end g.SDKUtil.getServerList(c)else local d=
BootstrapConfig.buildCobaltServerEntries()local e={{name="越南版本更新服",host="61.28.240.20",port=8001,hot=1,groupid=
"2900001",isRecall=0},{name="越南测试服",host="61.28.240.19",port=8001,hot=1,groupid="2909991",isRecall=0},{name=
"绿色服",host="61.28.240.41",port=8001,hot=1,groupid="2910001",isRecall=0},}for f,h in ipairs(e)do d[#d+1]=h end a:
_applyServerListState(d,BootstrapConfig.buildFallbackNoticeData())if b then b()end end end function getLoginedServerInfo(a,b)local c=
function(c)if type(c)=="table"and tostring(c.errornu)=="0"then local d={}local e=type(c.root)=="table"and type(c.root.role)==
"table"and c.root.role or{}for f,h in ipairs(e)do if a:getServerDataById(h.groupid)then table.insert(d,h)end end table.sort(d
,function(a,b)return(tonumber(a.level)or 0)>(tonumber(b.level)or 0)end)a._loginedServerList=d if b then b()end elseif
BootstrapConfig.isDevFallbackEnabled()then Logger.showTrace(
"[Bootstrap] /phone/loginrole unavailable in dev mode; continuing with empty role history")a._loginedServerList={}if b then
b()end else local i=function()a:getLoginedServerInfo(b)end g.alertManager:showConfirmAlert(nil,c and c.errordesc or"",lang(
"login_7"),i)end end g.SDKUtil.getLoginedServerInfo(c,g.pid)sendNotification(g.noteConst.LOGIN_USERINFO_REFRESH)end function
onDataReady(a)if g.isSDK then g.server=a:getLastServer()else g.server=a:getTestServer()end g.moduleManager.open(g.
sceneNameConst.loginServerScene)if not g.isSDK and(g.pid==nil or g.pid==0 or g.pid=="")then g.moduleManager.open(g.
panelNameConst.loginLoginPanel)end if g.config.currentOS or BootstrapConfig.isDesktopRuntime()then local b if g.isSDK then b=
function()a:setServer(a:getLastServer())a:checkImportantPara()end else b=function()sendNotification(g.noteConst.
LOGIN_USERINFO_REFRESH)a:checkImportantPara()end end if g.SDKUtil.getAppleReviewState()or not g.isSDK then a:platformLogin(b)
else g.moduleManager.open(g.panelNameConst.loginNoticePanel,{cb=function()a:platformLogin(b)end})end end end function
checkPlatformUserInfo(a,b)local c={idcardStatus=1,isForceRealName=0,is_fastreg=0,isAdult=1,isBindPhone=1,isConcern=1,
isFastUser=0,}if g.isQASimulation then g.SDKUtil.userExInfo=c sendNotification(g.noteConst.LOGIN_USERINFO_REFRESH)b()elseif g
.isSDK and not g.SDKUtil.getAppleReviewState()then local d=function(d)if type(d)=="table"and tostring(d.errornu)=="0"and
type(d.data)=="table"then g.SDKUtil.userExInfo=d.data else g.SDKUtil.userExInfo=c end sendNotification(g.noteConst.
LOGIN_USERINFO_REFRESH)local e=function()local a=g.SDKUtil.userExInfo or c if a.isForceRealName==1 and a.idcardStatus==0 and
a.isFastUser==0 then g.moduleManager.open(g.panelNameConst.loginIdentificationPanel)else b()end end a:checkAgreement(e)end g.
SDKUtil.getPlatformUserInfo(d)else g.SDKUtil.userExInfo=c sendNotification(g.noteConst.LOGIN_USERINFO_REFRESH)b()end end
function checkAgreement(a,b)if g.isQASimulation then b()return end if g.isSDK and not g.SDKUtil.getAppleReviewState()then
local c=function(a)if type(a)=="table"and tostring(a.errornu)=="0"and type(a.data)=="table"then local c=a.data if c.status==1
then local d=g.localDataManager:getValueForSDK(g.localDataConst.agreementData)local e={}if tostring(d)~="null"and d~=""then e
=_safeJsonDecode(d)or{}end if e[g.token]and e[g.token]==c.version then b()elseif g.platformUtil:compareVersion(g.pkgVersion,
"1.4.967")==1 then g.moduleManager.open(g.panelNameConst.loginAgreementPanel,{agreementData=e,agreeInfo=c,cb=b,isShow=false})
else b()end else b()end else b()end end g.SDKUtil.checkAgreement(c)else b()end end local function _syncSrv(b)return function()if type(g.server)=="table"and type(g.loginHash)=="table"then if tonumber(g.loginHash.port)then g.server.port=tonumber(g.loginHash.port)end if type(g.loginHash.host)=="string"and g.loginHash.host~=""then g.server.host=g.loginHash.host end end if b then b()end end end function getLoginHash(a,b,c)b=_syncSrv(b)if g.
isQASimulation then local d={openDateTime=g.server and g.server.openDateTime or BootstrapConfig.DEFAULT_OPEN_TIMESTAMP,
serverID=g.server and g.server.groupid or BootstrapConfig.getDefaultGroupId(),group_id=g.server and g.server.groupid or
BootstrapConfig.getDefaultGroupId(),plosgn=g.QAtestData and g.QAtestData.plosgn or 2,pid=g.pid,}local e=function(a)local c=
_safeJsonDecode(a)if type(c)=="table"then g.loginHash=c b()elseif BootstrapConfig.isDevFallbackEnabled()then g.loginHash=
BootstrapConfig.buildFallbackLoginHash(g.server,g.pid,g.SDKUtil.getUUID(),g.SDKUtil.getPL())b()end end local f=function(a,c,d
)if BootstrapConfig.isDevFallbackEnabled()then Logger.showTrace(
"[Bootstrap] QA simulation gethash HTTP offline; using fallback cobalt-relay loginHash")g.loginHash=BootstrapConfig.
buildFallbackLoginHash(g.server,g.pid,g.SDKUtil.getUUID(),g.SDKUtil.getPL())b()else Logger.showFatal("getHash failed")end end
g.http:get(BootstrapConfig.getSimulationHashUrl(),d,e,f,{isShowLoading=true})return end if g.isSDK then local h=function(d)g.
loginHash=d if type(d)=="table"and tostring(d.errornu)=="0"then a._retryingHash102=false b()else local e=tonumber(d and(d.
err_code or d.errornu))if e==102 then g.pid=nil if not a._retryingHash102 then a._retryingHash102=true a:platformLogin(
function()a:getLoginHash(b,c)end)return end a._retryingHash102=false g.alertSuspend:showAlert(d and d.errordesc or
"Session expired")elseif e==104 then g.noticeData=g.noticeData or BootstrapConfig.buildFallbackNoticeData()g.noticeData.desc=
g.noticeData.desc or""if g.noticeData.open==1 then g.alertManager:showConfirmAlert(lang("login_8"),g.noticeData.desc,lang(
"login_9"))elseif g.noticeData.desc==""then local f=(d and d.notice)or""g.alertManager:showConfirmAlert(lang("login_8"),f,
lang("login_9"))else g.alertSuspend:showAlert(lang("login_10"))end elseif e==113 then g.moduleManager.open(g.panelNameConst.
trans360Panel)elseif BootstrapConfig.isDevFallbackEnabled()then Logger.showTrace(
"[Bootstrap] /phone/gethash failed in dev mode; synthesizing local cobalt-relay ticket")g.loginHash=BootstrapConfig.
buildFallbackLoginHash(g.server,g.pid,g.SDKUtil.getUUID(),g.SDKUtil.getPL())b()return else g.alertSuspend:showAlert((d and d.
errordesc)or"getHash error")if e then Logger.showFatal(string.format("getHash error!code:%d",e))else Logger.showFatal(
"unknown error")end g.pid=nil end if c then c()end end end g.SDKUtil.getHash(h,g.server and g.server.groupid or
BootstrapConfig.getDefaultGroupId())else g.loginHash=BootstrapConfig.buildFallbackLoginHash(g.server,g.pid,g.SDKUtil.getUUID(
),g.SDKUtil.getPL())b()end end function prepareLogin(a)Logger.setLevel(Logger.kFatal)if g.isQASimulation then g.moduleManager
.open(g.sceneNameConst.loginSuperScene)else a:SDKinit()end end function getTestAccount(a)local b=0 if g.isDebug and g.
debugPid~=nil then b=g.debugPid else local c=g.localDataManager:getString(g.localDataConst.loginId)if type(c)=="string"and c
~=""then b=tonumber(c)or c else local d=g.localDataManager:getNumber(g.localDataConst.loginId)if d and d~=0 then b=d else b=
BootstrapConfig.getDefaultPid()end end end return b end function getTestServer(a)local b=nil local c=nil if g.isDebug and g.
debugHost and g.debugHost~=""then b=g.debugHost elseif not g.isSDK then local d=g.localDataManager:getString(g.localDataConst
.loginHostIp)if d~=""then b=d else b=BootstrapConfig.getRelayHost()end end local e=a._normalServerList or{}if b then for f,h
in ipairs(e)do if h.host==b then c=h break end end end if not c then local i=BootstrapConfig.getRelayHost()for j,k in ipairs(
e)do if k.host==i then c=k break end end end if not c then c=e[1]or BootstrapConfig.buildCobaltServerEntry()end return c end
function getLastServer(a)local b local c local d=a._normalServerList or{}local e=a._serverList or d if g.pid and g.recallOk==
1 and a._returnServerList and a._returnServerList[1]then c=a._returnServerList[1]else local f=a._defaultServer and#a.
_defaultServer or 0 if f~=0 then if g.pid then for h,i in ipairs(a._defaultServer)do if tostring(i[1])==tostring(g.pid)then b
=i[2]break end end else b=a._defaultServer[f][2]end end if b then for j,k in ipairs(e)do if tonumber(k.groupid)==tonumber(b)
then c=k break end end end end local l=#d if not c then if l==0 then c=BootstrapConfig.isDevFallbackEnabled()and
BootstrapConfig.buildCobaltServerEntry()or{name=lang("login_11"),hot=1}else local m=l>6 and 6 or l for n=1,m do local o=d[n]
if o and o.tj==1 then c=o break end end if not c then c=d[1]end end end return c end function setTestAccount(a,b,optToken,optUser)if b==nil or b==""then g.tipsManager:showTextTips(lang("login_12"))else local newPid=tostring(b)local changed=(tostring(g.pid or"")~=newPid)rawset(_G,"__KESTREL_AUTH_CLEARED__",nil)g.moduleManager.close(g.panelNameConst.loginLoginPanel)g.pid=b if changed then g.loginHash=nil end local tok=(type(optToken)=="string"and optToken~=""and optToken)or(not changed and type(g.token)=="string"and g.token~=""and g.token)or BootstrapConfig.getDefaultToken()g.token=tok if type(g.sdkLoginData)~="table"or tostring(g.sdkLoginData.pid or g.sdkLoginData.uid or g.sdkLoginData.userID or"")~=newPid then g.sdkLoginData=BootstrapConfig.buildFallbackLoginData(newPid)g.sdkLoginData.token=tok end if g.localDataManager and g.localDataConst and g.localDataConst.loginId then local numPid=tonumber(b)if numPid~=nil and tostring(numPid)==newPid then g.localDataManager:setNumber(g.localDataConst.loginId,numPid)else g.localDataManager:setString(g.localDataConst.loginId,newPid)end end if g.SDKUtil and type(g.SDKUtil.syncAuthSession)=="function"then g.SDKUtil.syncAuthSession(newPid,tok,tostring(optUser or newPid))end if g.isSDK then a:getLoginedServerInfo(function()a:setServer(a:getLastServer())end)end sendNotification(g.noteConst.LOGIN_ACCOUNT_CHANGED)sendNotification(g.noteConst.LOGIN_USERINFO_REFRESH)end end function
setServer(a,b)if b==nil then return end g.server=b sendNotification(g.noteConst.LOGIN_SERVER_CHANGED)end function
getServerDataById(a,b)if b==nil or type(a._serverList)~="table"then return nil end for c,d in ipairs(a._serverList)do if
tonumber(d.groupid)==tonumber(b)then return d end end return nil end function login(a)local b=function()local b=function()
local b=function()a:onLoginDataReady()end local c=function()end a:getLoginHash(b,c)end a:checkGameVersion(b)end if g.pid and
g.pid~=""and g.pid~=0 then b()else a:platformLogin(b)end end function checkImportantPara(a)if g.openTest and not g.
isQASimulation and not BootstrapConfig.isDesktopRuntime()then if g.isRefresh and(not g.isControl)and(not g.isDebug)then else
local b=g.isRefresh and"true"or"false"local c=g.isControl and"true"or"false"local d=g.isDebug and"true"or"false"g.
alertManager:showConfirmAlert(lang("login_15"),string.format("isRefresh %s\nisControl %s\nisDebug %s",b,c,d),lang("login_17")
)end end end function onLoginDataReady(a)local b=g.server or a:getLastServer()g.server=b local c=(g.isSDK and type(g.
loginHash)=="table"and type(g.loginHash.host)=="string"and g.loginHash.host~="")and g.loginHash.host or b.host or
BootstrapConfig.getRelayHost()local d=tonumber((g.isSDK and type(g.loginHash)=="table"and g.loginHash.port)or b.port)or
BootstrapConfig.getRelayPort()g.host=c local e=g.network:connect(c,d)if e then g.loadingManager:showDataLoading(
"showLoginProtect")Logger.showTrace("connect ",e,c,d)local f=function(b,c)a:onUserLogin(b,c)end local h=g.SDKUtil.
getDeviceInfo()local i=(type(h)=="table"and(h.Model or h.model))or"PC"local j=g.SDKUtil.getPL()g.loginHash=type(g.loginHash)
=="table"and g.loginHash or BootstrapConfig.buildFallbackLoginHash(b,g.pid,g.SDKUtil.getUUID(),j)g.loginHash.record={}g.
timestamp=type(g.timestamp)=="table"and g.timestamp or{}if g.pid~=nil then for k,l in ipairs(g.timestamp)do local m={userID=g
.loginHash.qid or tostring(g.pid),platform=j,device_model=i,timestamp=l,}g.loginHash.record[#g.loginHash.record+1]=m end end
local n=g.scrVersion or(type(g.pkgVer)=="table"and g.pkgVer.script)or BootstrapConfig.DEFAULT_SCRIPT_VERSION g.util.dump(g.
loginHash,"CS_USER_LOGINCS_USER_LOGIN==========11111")g.network:sendMsg(g.netConst.CS_USER_LOGIN,f,{g.loginHash,g.SDKUtil.
getUUID(),n})else Logger.showTrace("connect failedFunc",c,d)g.alertSuspend:showAlert(lang("login_14"))end end function
onUserLogin(a,b,c)g.timestamp={}if g.isSDK then if g.server and g.server.groupid then a:addToDefaultServer(g.server.groupid)g
.localDataManager:setString(g.localDataConst.serverGroupIds,cjson.encode(a._defaultServer))end elseif g.isDebug==false then
local d=tonumber(g.pid)if d~=nil then g.localDataManager:setNumber(g.localDataConst.loginId,d)else g.localDataManager:
setString(g.localDataConst.loginId,tostring(g.pid or""))end if g.server and g.server.host then g.localDataManager:setString(g
.localDataConst.loginHostIp,g.server.host)end end a:getUserBeforLogin()end function getUserBeforLogin(a)local b=function(b,c)
a:onGetUserBeforLogin(b,c)end g.network:sendMsg(g.netConst.CS_GET_USER_BEFRO_LOGIN,b)end function onGetUserBeforLogin(a,b,c)
if type(b)~="table"or b.uid==nil then a.isCreateUser=true a:_beforeLoginLogic()else a:loginUid(b.uid)end end function
_beforeLoginLogic(a)g.loadingManager:hideDataLoading("showLoginProtect")g.guideUIManager:showFirstFightUI()
SpecialTextEventDto=require("game.struct.story.storyEvents.SpecialTextEventDto")local b=g.databaseManager.storyBattleReader:
getRowById(1)if b and b.content then local c=string.gsub(b.content,"\\n","\n")local d={c}end a:_beforeLoginBattle()end
function _beforeLoginBattle(a)GuideConst=require("game.consts.GuideConst")copyProxy=require("game.modules.copy.CopyProxy"):
ins()local b=GuideConst.FIRST_COPY_ID copyProxy:fightById(b,nil,true,true)end function loginUid(a,b)local c=function(b,c)a:
onloginUid(b,c)end g.network:sendMsg(g.netConst.CS_USER_USERLOGIN,c,{b})end function onloginUid(a,b,c)if b=="ok"then a.
initDataProxy=LoginInitDataProxy:ins()a.initDataProxy:checkDataAvialable(function(...)a:dataAvialable()end)elseif b=="fail"
then g.loadingManager:hideDataLoading("showLoginProtect")g.alertManager:showConfirmAlert(lang("login_15"),lang("login_16"),
lang("login_17"))else g.loadingManager:hideDataLoading("showLoginProtect")local d=g.util:splitBy(tostring(b or""),"[^%:]+")
local e=tonumber(d[2])or os.time()local f=tostring(d[3]or"")g.alertManager:showConfirmAlert(lang("login_18"),string.format(
lang("login_19"),f,os.date("%y-%m-%d %X",e)),lang("login_20"),restartGame)end end function dataAvialable(a)local b=type(g.
loginHash)=="table"and g.loginHash.qid or tostring(g.pid or"")if a.isCreateUser then g.SDKUtil.trackEvent("af_create_role",{
uid=b,role_id=g.mainData.userdata.pid,server_id=g.mainData.userdata.server_id,})g.SDKUtil.sendInformationToPlatform("0")a.
isCreateUser=false end g.SDKUtil.trackEvent("af_login",{uid=b})a.initDataProxy=nil local c=function()g.guideManager:run()end
g.festivalManager:initDb(c)end function addToDefaultServer(a,b)a._defaultServer=type(a._defaultServer)=="table"and a.
_defaultServer or{}local c=true for d,e in ipairs(a._defaultServer)do if tostring(e[1])==tostring(g.pid)then e[2]=b c=false
break end end if c then if#a._defaultServer>=20 then table.remove(a._defaultServer,1)end table.insert(a._defaultServer,{g.pid
,b})end end _B(_M,"dispose",2)end end,true)_R("game/modules/login/LoginServerItem",function(...)module(...,_SU
"BaseListViewCell",_PS)LoginProxy=_RM("login.LoginProxy"):ins()function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new(
"UI_login_serverItem_new")a:addChild(a.panel)a.stateImg=a.panel:getUIByName("Image_state")a.serverName=a.panel:getUIByName(
"Label_serverName")a.serverBtn=a.panel:getUIByName("Button_server")g.util.addLabelStrokeHex(a.serverName,"000000",1)end
function setData(a,b,c)super.setData(a,b)if b.status==2 then g.util:shader(a.panel,1,true)else g.util:shader(a.panel,0,true)
end local d="hot"if b.status==2 then d="maintained"elseif b.new==1 then d="new"elseif b.hot==1 then d="hot"end a.stateImg:
loadTexture(string.format("%slogin/login_choice_%s.png",g.resPathConst.UiSource,d))if g.isQASimulation then a.serverName:
setText(string.format("%s",b.name))else a.serverName:setText(string.format("%s",b.name))end a.serverBtn:
addTouchEventListener(function(a,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK
)elseif c==TOUCH_EVENT_ENDED then LoginProxy:setServer(b)g.moduleManager.close(g.panelNameConst.loginServerNewPanel)end end)
end end)_R("game/modules/login/LoginServerNewItem",function(...)module(...,_SU"BaseListViewCell",_PS)LoginProxy=_RM(
"login.LoginProxy"):ins()function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_login_serverListItem_new")a:addChild(a
.panel)a.serverName=a.panel:getUIByName("Label_serverNum")a.serverBtn=a.panel:getUIByName("Button_server")g.util.
addLabelStrokeHex(a.serverName,"000000",1)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound(
))end function setData(a,b,c)super.setData(a,b)if not b then return end a:addNoter()a.data=b local d=LoginProxy.
_normalServerListAll or{}a.total_server_list_num=#d a.diff=(tonumber(a.data.index)or 1)*30 a.start_index=math.max(1,a.diff-29
)a.end_index=(a.diff>=a.total_server_list_num)and a.total_server_list_num or a.diff a.serverName:setText(a.start_index.."-"..
a.end_index..lang("translate_2506"))end _B(_M,"createTabEvent",2639)function createTabSound(a)local b={}b["Button_server"]=g.
soundConst.SOUND_UI_NORMAL_TABBUTTON return b end function onServerList(a,b)if not a.data then return end if a.isSelect and b
and b.data and b.data.click_out then a:cancelSelected()end end function initServerBtn(a)local b=#(LoginProxy.
_normalServerListAll or{})local c=math.ceil(b/30)if a.data and a.data.index==c then a.init=true a.isSelect=true a.serverBtn:
loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_rank_select"))end end function
setSelected(a,b)if a.isSelect then return end a.isSelect=true a.serverBtn:loadTextureNormal(string.format("%s%s.png",g.
resPathConst.PublicSource,"button/public_button_rank_select"))local c=LoginProxy._normalServerListAll or{}local d={}for e=a.
start_index,a.end_index do if c[e]~=nil then table.insert(d,c[e])end end sendNotification(g.noteConst.
NOTE_LOGIN_SELECT_SERVER,d)sendNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST)end function cancelSelected(a)a.isSelect=false
a.serverBtn:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_rank"))end function
addNoter(a)if not hasNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST,a)then regNotification(g.noteConst.
NOTE_LOGIN_SERVER_LIST,a.onServerList,a)end end function removeNoter(a)if hasNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST,
a)then removeNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST,a)end end _B(_M,"dispose",994)end)_R(
"game/modules/login/LoginServerNewPanel",function(...)module(...,_SU"BasePanel",_PS)LoginProxy=_RM("login.LoginProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LoginLoginedServerItem=_RM"login.LoginLoginedServerItem"
LoginServerItem=_RM"login.LoginServerItem"LoginServerNewItem=_RM"login.LoginServerNewItem"function ctor(a,b,c)super.ctor(a,b)
local d=LoginProxy._normalServerList or{}LoginProxy._normalServerListAll=a:reverseTable(d)LoginProxy._normalServerListRe={}a.
total_server_list_num=#LoginProxy._normalServerListAll if a.total_server_list_num>0 then local e=math.ceil(a.
total_server_list_num/30)a.diff=e*30 a.start_index=math.max(1,a.diff-29)a.end_index=(a.diff>=a.total_server_list_num)and a.
total_server_list_num or a.diff for f=a.start_index,a.end_index do if LoginProxy._normalServerListAll[f]~=nil then table.
insert(LoginProxy._normalServerListRe,LoginProxy._normalServerListAll[f])end end end a:addNoter()a:initPanel()end function
addNoter(a)if not hasNotification(g.noteConst.NOTE_LOGIN_SELECT_SERVER,a)then regNotification(g.noteConst.
NOTE_LOGIN_SELECT_SERVER,a.onSelectServer,a)end if not hasNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST,a)then
regNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST,a.onServerList,a)end end function removeNoter(a)removeNotification(g.
noteConst.NOTE_LOGIN_SERVER_LIST,a)removeNotification(g.noteConst.NOTE_LOGIN_SELECT_SERVER,a)end function initPanel(a)a.panel
=g.baseJsonUI:new("UI_login_serverPanel_new")a:addWidget(a.panel)a.serverBtnMine=a.panel:getUIByName("Button_server_mine")a.
serverBtnBack=a.panel:getUIByName("Button_server_back")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:initLeft()a:initRight()a:setOutSideClose(true,nil,true)end function initLeft(a)local b=a.panel:
getUIByName("ListView_loginedServerList_left")b:setDirection(1)a.listViewLeftCellAdapter=ListViewWithBaseCellAdapter:new()a.
listViewLeftCellAdapter:regUI(b,LoginServerNewItem,76,0,1,318,0)local c=#(LoginProxy._normalServerListAll or{})local d=math.
ceil(c/30)local e={}for f=1,d do table.insert(e,{index=d-f+1})end a.listViewLeftCellAdapter:resetData(e)local h=LoginProxy.
_loginedServerList or{}if#h>0 then a:onServerList()a.listViewLeftCellAdapter._curSelectCellIndex=nil sendNotification(g.
noteConst.NOTE_LOGIN_SERVER_LIST,{click_out=true})a.serverBtnMine:loadTextureNormal(string.format("%s%s.png",g.resPathConst.
PublicSource,"button/public_button_rank_select"))elseif d>0 then a.listViewLeftCellAdapter:selectedIndex(1)end end function
initRight(a)local b=LoginProxy._loginedServerList or{}local c=a.panel:getUIByName("ListView_loginedServerList")c:
setDirection(1)a.listViewRightCellAdapter=ListViewWithBaseCellAdapter:new()if#b>0 then a.listViewRightCellAdapter:regUI(c,
LoginLoginedServerItem,76,0,2,318,0)a.listViewRightCellAdapter:resetData(b)else a.listViewRightCellAdapter:regUI(c,
LoginServerItem,76,5,2,318,0)a.listViewRightCellAdapter:resetData(a:reverseTable(LoginProxy._normalServerListRe or{}
))sendNotification(g.noteConst.NOTE_LOGIN_INIT_SERVER_LIST)end end function onSelectServer(a,b)if a.listViewRightCellAdapter
then a.listViewRightCellAdapter:dispose()end local c=a.panel:getUIByName("ListView_loginedServerList")c:setDirection(1)a.
listViewRightCellAdapter=ListViewWithBaseCellAdapter:new()a.listViewRightCellAdapter:regUI(c,LoginServerItem,76,0,2,318,0)a.
listViewRightCellAdapter:resetData(a:reverseTable((b and b.data)or{}))end function onServerList(a)a.serverBtnMine:
loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_rank"))a.serverBtnBack:
loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_rank"))end function
createTabSound(a)local b={}b["Button_server_mine"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_server_back"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Button_server_mine"]=function()a:
onClickServerMine()end b["Button_server_back"]=function()a:onClickServerBack()end return b end function onClickServerBack(a)a
:onServerList()a.listViewLeftCellAdapter._curSelectCellIndex=nil sendNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST,{
click_out=true})a.serverBtnBack:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,
"button/public_button_rank_select"))if a.listViewRightCellAdapter then a.listViewRightCellAdapter:dispose()end local b=a.
panel:getUIByName("ListView_loginedServerList")b:setDirection(1)a.listViewRightCellAdapter=ListViewWithBaseCellAdapter:new()a
.listViewRightCellAdapter:regUI(b,LoginServerItem,76,0,2,318,0)a.listViewRightCellAdapter:resetData(LoginProxy.
_returnServerList or{})end function onClickServerMine(a)a:onServerList()a.listViewLeftCellAdapter._curSelectCellIndex=nil
sendNotification(g.noteConst.NOTE_LOGIN_SERVER_LIST,{click_out=true})a.serverBtnMine:loadTextureNormal(string.format(
"%s%s.png",g.resPathConst.PublicSource,"button/public_button_rank_select"))if a.listViewRightCellAdapter then a.
listViewRightCellAdapter:dispose()end local b=a.panel:getUIByName("ListView_loginedServerList")b:setDirection(1)a.
listViewRightCellAdapter=ListViewWithBaseCellAdapter:new()a.listViewRightCellAdapter:regUI(b,LoginLoginedServerItem,76,0,2,
318,0)a.listViewRightCellAdapter:resetData(LoginProxy._loginedServerList or{})end function getName(a)return g.panelNameConst.
loginServerNewPanel end function clear(a)a:removeNoter()if a.listViewLeftCellAdapter then a.listViewLeftCellAdapter:dispose()
end if a.listViewRightCellAdapter then a.listViewRightCellAdapter:dispose()end super.clear(a)end function reverseTable(a,b)
local c={}if type(b)~="table"then return c end for d=1,#b do table.insert(c,b[#b-d+1])end return c end end)_R(
"game/modules/login/LoginServerPanel",function(...)module(...,_SU"BasePanel",_PS)LoginProxy=_RM("login.LoginProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LoginLoginedServerItem=_RM"login.LoginLoginedServerItem"
LoginServerItem=_RM"login.LoginServerItem"_B(_M,"ctor",2049)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_login_serverPanel")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true,nil,true)end function initComp(a)local b=a.
panel:getUIByName("ListView_loginedServerList")b:setDirection(1)a.loginedServerLVA=ListViewWithBaseCellAdapter:new()a.
loginedServerLVA:regUI(b,LoginLoginedServerItem,76,4,2,318,0)a.loginedServerLVA:resetData(LoginProxy._loginedServerList)local
c=a.panel:getUIByName("ListView_returnServerList")c:setDirection(1)a.returnServerLVA=ListViewWithBaseCellAdapter:new()a.
returnServerLVA:regUI(c,LoginServerItem,76,4,2,318,0)a.returnServerLVA:resetData(LoginProxy._returnServerList)local d=a.panel
:getUIByName("ListView_serverList")d:setDirection(1)a.serverLVA=ListViewWithBaseCellAdapter:new()a.serverLVA:regUI(d,
LoginServerItem,76,4,2,318,0)a.serverLVA:resetData(LoginProxy._normalServerList)end function getName(a)return g.
panelNameConst.loginServerPanel end function clear(a)if a.serverLVA then a.serverLVA:dispose()end if a.loginedServerLVA then
a.loginedServerLVA:dispose()end super.clear(a)end end)_R("game/modules/login/LoginServerScene",function()return function(...
)module(...,_SM"login.LoginBackgroundScene",_PS)local okBoot,BootstrapConfig=pcall(require,"config.BootstrapConfig")if not
okBoot or type(BootstrapConfig)~="table"then BootstrapConfig={DEFAULT_FONT_NAME="FZY4JW--GB1-0.ttf",
autoAcceptAgreementOnDesktop=true,isDesktopRuntime=function()return true end,getDefaultFontName=function()return
"FZY4JW--GB1-0.ttf"end,getProtocolStatusKey=function(a)if a==nil or a==""then return"protocolStatus_guest"end return
"protocolStatus"..tostring(a)end,}end LoginProxy=_RM("login.LoginProxy"):ins()EffectSpineSprite=require(
"game.sprite.spineSprite.EffectSpineSprite")EditBox=_RU"EditBox"function ctor(a,b)super.ctor(a,b)g.timestamp={}end function
initScene(a,b)a:loadRes()a:initComp()a:regNote()end function initComp(a)local b="UI_login_main"if g.isGreenPack then b=
"UI_login_main_green"end a.panel=g.baseJsonUI:new(b)g.util:shader(a.panel:getUIByName("Panel_1"),a.isGray,true)a:addWidget(a.
panel)a.serverNameLab=a.panel:getUIByName("Label_serverName")local c=a.panel:getUIByName("Label_version")local d=a.panel:
getUIByName("Button_changeAccount")local e=a.panel:getUIByName("Button_removeRes")a.stateImg=a.panel:getUIByName(
"Image_state")a.QAserverBtn=a.panel:getUIByName("Button_QAserver")a.QAserverImg=a.panel:getUIByName("Image_QAserver")a.
agreementBtn=a.panel:getUIByName("Button_agreement")a.agreementBtn:setVisible(false)a.img_agreement_bg=a.panel:getUIByName(
"Image_yes_bg")a.img_yes=a.panel:getUIByName("Image_yes")a.img_yes:setVisible(false)a.image_children_protect=a.panel:
getUIByName("Image_children_protect")a.image_children_protect:setVisible(false)a.he=a.panel:getUIByName("Label_he2")a.he:
setVisible(false)a.he1=a.panel:getUIByName("Label_he")a.he1:setText(lang("ui_595"))a.image_18=a.panel:getUIByName("Image_18+"
)a.image_18:setVisible(not g.SDKUtil.getAppleReviewState())a.image_4=a.panel:getUIByName("Image_4")a.image_4:setVisible(g.
isGreenPack==true)e:setVisible(false)a.childrenBtn=a.panel:getUIByName("Button_children")a.childrenBtn:setVisible(false)a.
bgImg=a.panel:getUIByName("Image_bg")a.fixedBg=a.panel:getUIByName("Panel_fixedBg")a.panel_CG=a.panel:getUIByName(
"Panel_CGTX1")g.util.addLabelStrokeHex(a.serverNameLab,"000000",1)d:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:
addSceneTX()a:onAccountChg()a:onServerChg()a:refreshQAComp()if g.openTest then c:setVisible(false)else local f if g.
pkgVersion~=nil then local h=(g.platformConfig and g.platformConfig.pl)or"vngandroid"f=string.format(lang("login_21"),
tostring(g.pkgVersion),tostring(g.scrVersion or""),tostring(h))else f=lang("login_22")end c:setText(f)end if not g.openTest
then local i=Label:create()local j=g.databaseManager.arenaConfigReader:getRowById(1)local k=j and j.reward_time or""i:
setPosition(ccp(100,600))i:setFontSize(20)a.panel:addChild(i)local l=g.databaseManager.skillReader:getRowById(103)local m=l
and l.name or""i:setText(k.." "..m)end local n=require("config.TestConfig").isHappy if n then c:setText("happy")c:setVisible(
true)end a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())CCDirector:sharedDirector():
getScheduler():setTimeScale(1)end function refreshQAComp(a)if g.isQASimulation then a.QAserverBtn:setVisible(true)local b=
CCSizeMake(200,30)a.QAServerInput=EditBox:new(b,nil,true)a.QAServerInput:setText("")a.QAServerInput:setFont(BootstrapConfig.
getDefaultFontName(),24)a.QAServerInput:setMaxLength(5)a.QAServerInput:setAnchorPoint(CCPoint(0.5,0.5))a.QAServerInput:
setPosition(ccp(0,0))a.QAserverImg:addNode(a.QAServerInput)else a.QAserverBtn:setVisible(false)end end function
clearTimeStamp(a)if g.pid~=nil and g.pid~=""then g.localDataManager:setValue(BootstrapConfig.getProtocolStatusKey(g.pid),"1")
end g.timestamp={}end function createTabEvent(a)local b={}b["Button_start"]=function()if a.img_agreement_bg:isVisible()then
local b=BootstrapConfig.getProtocolStatusKey(g.pid)local c=g.localDataManager:getValue(b)if c~="2"and not a.isYes then g.
alertSuspend:showAlert(lang("translate_2361"))return end end if not g.server then g.server=LoginProxy:getLastServer()end if g
.server and g.server.host then LoginProxy:login()end end b["Button_changeAccount"]=function()print("press changeAccount====",
g.pid)a:clearTimeStamp()if g.isSDK then if g.pid then g.bLogoutRestart=false local b=function(b)g.bLogoutRestart=true a:
onUserInfoChg()end g.SDKUtil.logout(b)else local c=function()LoginProxy:setServer(LoginProxy:getLastServer())a:onUserInfoChg(
)end LoginProxy:platformLogin(c)end else g.moduleManager.open(g.panelNameConst.loginLoginPanel)if g.pid then a:onUserInfoChg(
)end end end b["Image_server"]=function()g.moduleManager.open(g.panelNameConst.loginServerNewPanel)end b["Button_removeRes"]=
function()local b=lang("translate_1050")local c=function()a:removeResPack()end local d=lang("friend_18")local e=lang(
"friend_19")local f=lang("translate_1051")g.alertManager:showAlert(b,c,d,nil,e,f)end b["Button_QAserver"]=function()local b=a
.QAServerInput and tonumber(a.QAServerInput:getText())or nil local c=LoginProxy._normalServerList or{}if b and b>0 and b<=#c
then LoginProxy:setServer(c[#c-b+1])else g.alertSuspend:showAlert(lang("translate_1762"))end end b["Button_agreement"]=
function()a:checkAgreement()end b["Image_yes_bg"]=function()a.isYes=not a.isYes if a.isYes then a.status="2"g.timestamp=type(
g.timestamp)=="table"and g.timestamp or{}if g.pid then g.timestamp[#g.timestamp+1]=g.timeManager:getServerTime()+3600*24 end
else a.status="1"end g.localDataManager:setValue(BootstrapConfig.getProtocolStatusKey(g.pid),a.status)a.img_yes:setVisible(a.
isYes)end b["Image_xieyi"]=function()a:openAgreement("newUserAgree",lang("ui_2974"))end b["Image_yinsi"]=function()a:
openAgreement("newUserPrivacy",lang("translate_2851"))end b["Image_children_protect"]=function()a:openAgreement(
"userChildPrivacy",lang("translate_3019"))end return b end function openAgreement(a,b,c)local d=function(a)Logger.showTrace({
"func = openAgreement",a})if type(a)=="table"and tostring(a.errornu)=="0"and type(a.data)=="table"then local d=a.data g.
moduleManager.open(g.panelNameConst.loginAgreement2Panel,{agreeInfo=d,webUrl=d[b]or"",title=c,isShow=true})else g.
alertSuspend:showAlert(lang("translate_2175"))end end g.SDKUtil.checkAgreement(d)end function checkAgreement(a)local b=
function(a)if type(a)=="table"and tostring(a.errornu)=="0"and type(a.data)=="table"then local b=a.data g.moduleManager.open(g
.panelNameConst.loginAgreementPanel,{agreeInfo=b,isShow=true})else g.alertSuspend:showAlert(lang("translate_2175"))end end g.
SDKUtil.checkAgreement(b)end function removeResPack(a)g.util:removeDir(g.writablePath.."Resources")if BTUtil and type(BTUtil.
exitNow)=="function"then BTUtil:exitNow()end end function createTabSound(a)local b={}b["Button_start"]=g.soundConst.
SOUND_LOGIN_LOGIN b["Button_changeAccount"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_removeRes"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_QAserver"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_agreement"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_children"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"onAccountChg",2)function
onServerChg(a)local b=g.server or LoginProxy:getLastServer()or{}g.server=b a.serverNameLab:setText(tostring(b.name or""))
local c="hot"if b.status==2 then c="maintained"elseif b.new==1 then c="new"elseif b.hot==1 then c="hot"end a.stateImg:
loadTexture(string.format("%slogin/login_choice_%s.png",g.resPathConst.UiSource,c))pcall(function()local srvBar=a.panel:
getUIByName("Image_server")if srvBar and a.stateImg and a.serverNameLab then local barW=srvBar:getSize().width local barAp=
srvBar:getAnchorPoint()local baseLeft=-barW*((barAp and barAp.x)or 0.5)if a.stateImg:getPositionX()>0 and baseLeft<0 then
baseLeft=0 end a.stateImg:setPositionX(baseLeft+34)a.serverNameLab:setAnchorPoint(ccp(0,0.5))a.serverNameLab:setPositionX(
baseLeft+68)local chgImg=UIHelper:seekWidgetByName(srvBar,"Image_changeServer")or UIHelper:seekWidgetByName(srvBar,
"Label_changeServer")if chgImg then chgImg:setPositionX(baseLeft+barW-76)end end local agreeParent=a.img_agreement_bg and a.
img_agreement_bg:getParent()if agreeParent then local lblRead=UIHelper:seekWidgetByName(agreeParent,"Label_xieyi")or UIHelper
:seekWidgetByName(agreeParent,"Label_agree")or UIHelper:seekWidgetByName(agreeParent,"Label_19")local imgXieyi=a.panel:
getUIByName("Image_xieyi")local lblHe=a.he1 local imgYinsi=a.panel:getUIByName("Image_yinsi")if not lblRead then local kids=
agreeParent:getChildren()if kids then local cnt=kids:count()for idx=0,cnt-1 do local k=kids:objectAtIndex(idx)if k and k~=
lblHe and k.getStringValue and tostring(k:getStringValue()):find("đọc")then lblRead=k break end end end end if lblRead and
imgXieyi and lblHe and imgYinsi then local items={a.img_agreement_bg,lblRead,imgXieyi,lblHe,imgYinsi}local widths={}local
totalW=0 for idx,w in ipairs(items)do local wsz=w:getContentSize()local ww=(wsz and wsz.width or 30)*(w:getScaleX()or 1)
widths[idx]=ww totalW=totalW+ww+(idx>1 and 8 or 0)end local pW=(agreeParent.getSize and agreeParent:getSize().width)or 0
local curX=(pW>200)and((pW-totalW)*0.5)or(-totalW*0.5)for idx,w in ipairs(items)do local ap=w:getAnchorPoint()local ax=(ap
and ap.x)or 0.5 w:setPositionX(curX+widths[idx]*ax)curX=curX+widths[idx]+8 end end end end)end function getName(a)return g.
sceneNameConst.loginServerScene end function playBgMusic(a)AudioEngine.playEffectByID(99)AudioEngine.playMusicByID(120000)end
_B(_M,"clear",1679)function setTouchPriorityForSelf(a,b)super.setTouchPriorityForSelf(a,b)if a.QAServerInput then a.
QAServerInput:setTouchPriority(a:getTouchPriority()-1)end end function onUserInfoChg(a)local b=true g.protocolStatus=true
local c=BootstrapConfig.getProtocolStatusKey(g.pid)local d=g.localDataManager:getValue(c)if(d==nil or d=="")and g.pid~=nil
and g.pid~=""and BootstrapConfig.autoAcceptAgreementOnDesktop and BootstrapConfig.isDesktopRuntime()then d="2"g.
localDataManager:setValue(c,"2")g.timestamp=type(g.timestamp)=="table"and g.timestamp or{}g.timestamp[#g.timestamp+1]=g.
timeManager:getServerTime()+3600*24 end print("g.protocolStatus======",tostring(g.pid),tostring(g.protocolStatus),tostring(d)
)if g.protocolStatus then a.agreementBtn:setVisible(false)a.img_agreement_bg:setVisible(b)a.isYes=(d=="2")and(g.pid~=nil and
g.pid~="")a.img_yes:setVisible(a.isYes)else a.agreementBtn:setVisible(b)end end function regNote(a)regNotification(g.
noteConst.LOGIN_ACCOUNT_CHANGED,a.onAccountChg,a)regNotification(g.noteConst.LOGIN_SERVER_CHANGED,a.onServerChg,a
)regNotification(g.noteConst.LOGIN_USERINFO_REFRESH,a.onUserInfoChg,a)end function removeNote(a)removeNotification(g.
noteConst.LOGIN_ACCOUNT_CHANGED,a)removeNotification(g.noteConst.LOGIN_SERVER_CHANGED,a)removeNotification(g.noteConst.
LOGIN_USERINFO_REFRESH,a)end function testSpine(a)g.moduleManager.openScene(g.sceneNameConst.TestSpineScene)end end end,true
)_R("game/modules/login/LoginSuperScene",function()return function(...)module(...,_SU"BaseScene",_PS)local okBoot,
BootstrapConfig=pcall(require,"config.BootstrapConfig")if not okBoot or type(BootstrapConfig)~="table"then BootstrapConfig={
DEFAULT_FONT_NAME="FZY4JW--GB1-0.ttf",isDevFallbackEnabled=function()return true end,getDefaultFontName=function()return
"FZY4JW--GB1-0.ttf"end,getDefaultPid=function()return"636df6782106606d"end,getSimulationPidUrl=function()return
"http://127.0.0.1:8080/api/login/createUser/guest"end,}end LoginProxy=_RM("login.LoginProxy"):ins()function ctor(a,b)super.
ctor(a,b)local c="UI_login_main"if g.isGreenPack then c="UI_login_main_green"end a.panel=g.baseJsonUI:new(c)a:addWidget(a.
panel)a.bgImg=a.panel:getUIByName("Image_bg")a.QAserverBtn=a.panel:getUIByName("Button_QAserver")a.QAserverBtn:setVisible(
false)a.childrenBtn=a.panel:getUIByName("Button_children")a.childrenBtn:setVisible(false)local d=a.panel:getUIByName(
"Label_version")if g.openTest then d:setVisible(false)end a.image_18=a.panel:getUIByName("Image_18+")a.image_18:setVisible(
not g.SDKUtil.getAppleReviewState())a.image_4=a.panel:getUIByName("Image_4")a.image_4:setVisible(not g.SDKUtil.
getAppleReviewState()or g.isGreenPack)a:sceneReady()a:createSuperUI()end function createSuperUI(a)local b=require("ui.Button"
)local c={"jsonUI/publicSource/button/public_button_xuanqu.png","",""}local d={{pl="vngandroid",os="android",name=
"vngandroid",plosgn=2},{pl="vngios",os="ios",name="vngios",plosgn=16},}a.chooseBtns={}a.plData=d[1]for e,f in ipairs(d)do
local function h()a.plData=f a.infoLab:setText(f.name)end a.chooseBtns[e]=b:new({title=f.name,onClick=h,bgs=c})a:showBtn(a.
chooseBtns[e],ccp(e*180,600))end local function i(b)g.pid=b g.recallOk=0 g.QAtestData={pl=a.plData.pl,os=a.plData.os,plosgn=a
.plData.plosgn,pid=b,}g.SDKUtil.setSimulationInfo(g.QAtestData)LoginProxy:SDKinit()end local function j()if not a.plData then
g.alertSuspend:showAlert(lang("translate_340"))return end local b=a.mainInputField:getText()if b==nil or b==""then b=
BootstrapConfig.getDefaultPid()end local c=function(a)local c=b if type(a)=="string"and a~=""then if cjson and type(cjson.
decode)=="function"then local d,e=pcall(cjson.decode,a)if d and type(e)=="table"and(e.pid or e.uid)then c=tostring(e.pid or e
.uid)else c=a end else c=a end end i(c)end local d=function(a,c,d)if BootstrapConfig.isDevFallbackEnabled()then i(b)else
error("getPid failed")end end g.http:get(BootstrapConfig.getSimulationPidUrl(),{pid=b,deviceID=b},c,d,{isShowLoading=true})
end a.enterBtn=b:new({title=lang("translate_341"),onClick=j,bgs=c})a:showBtn(a.enterBtn,ccp(600,50))a.infoLab=Label:create()a
.infoLab:setPosition(ccp(600,200))a.infoLab:setFontSize(22)a.infoLab:setText(a.plData.name)a.panel:addChild(a.infoLab)a.
inputBg=ImageView:create()a.inputBg:loadTexture("jsonUI/publicSource/bg/public_bg_smallPop.png")a.inputBg:setPosition(ccp(600
,150))a.panel:addChild(a.inputBg)local k=CCSizeMake(400,30)local l="jsonUI/publicSource/bg/public_bg_smallPop.png"a.
mainInputField=CCEditBox:create(k,CCScale9Sprite:create(l,CCRect(0,0,4,4),CCRect(1,1,2,2)))a.mainInputField:setPlaceHolder(
lang("heroFormation_25"))a.mainInputField:setText(BootstrapConfig.getDefaultPid())a.mainInputField:setFont(BootstrapConfig.
getDefaultFontName(),22)a.mainInputField:setMaxLength(64)a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)a.
mainInputField:setReturnType(kKeyboardReturnTypeSend)a.panel:addNode(a.mainInputField)a.mainInputField:setTouchPriority(-255)
a.mainInputField:setAnchorPoint(ccp(0.5,0.5))a.mainInputField:setPosition(ccp(600,150))end _B(_M,"showBtn",3415)function
getName(a)return g.sceneNameConst.loginSuperScene end _B(_M,"clear",221)end end,true)
