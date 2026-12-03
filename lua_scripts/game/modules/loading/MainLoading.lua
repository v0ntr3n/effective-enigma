module(...,seeall("game.modules.loading.BaseLoading"),package.seeall)
CustomProgressBar=require("ui.progressBar.CustomProgressBar")
RaffleNewHeroItem=require("game.modules.raffle.RaffleNewHeroItem")
BaseSkillIcon=require("game.struct.icon.BaseSkillIcon")
BaseCountryIcon=require("game.struct.icon.BaseCountryIcon")
LabelTyperDecorate=require("ui.LabelTyperDecorate")
ARM_PATH="common/"
PROGRESS_BAR_ARM="loadingjindutiaoTX"
PROGRESS_LIGHT_ARM="loadingjindutiaoTX_guangbiao"
LOADING_ARMATURE_URL="loading"
function hide(a)
a._bar:setPercent(100)
local b=CCDelayTime:create(1/60)
local c=CCCallFunc:create(function()
super.hide(a)
end)
a:runAction(CCSequence:createWithTwoActions(b,c))
end
function initContent(a)
super.initContent(a)
a:loadRes()
a:_initBg()
a._allLoadingIds=g.databaseManager.loadingReader:getAllIds()
a:_resetHero(a:_randomByTable(a._allLoadingIds))
a._scheduler=CCDirector:sharedDirector():getScheduler()
a._layout=g.baseJsonUI:new("UI_login_loading")
a:addChild(a._layout)
a._progressLbl=a._layout:getUIByName("Label_rate")
a._progressImg=a._layout:getUIByName("Image_progressBg")
g.util.addLabelStroke(a._progressLbl,ccc3(0,0,0))
a:addProgressArm()
a._schedulerId=g.timerManager:addTimer(1/30,function(...)a:_refreshProgress()end)
a._allTipIds=g.databaseManager.tipsReader:getAllIds()
a._tipsLbl=a._layout:getUIByName("Label_hint")
a._tipsLbl:setText("")
a:_resetTips(a:_randomByTable(a._allTipIds))
g.util.addLabelStrokeHex(a._progressLbl,"000000")
local b=g.resPathConst.PublicSource.."icon/public_icon_loadinglogo.png"
if g.isGreenPack then
b=g.resPathConst.PublicSource.."icon/public_icon_loadinglogo_green.png"
end
a.logo=ImageView:create()
a.logo:setAnchorPoint(CCPoint(1,1));
a.logo:loadTexture(b)
a.logo:setPosition(ccp(g.config.fixSize.width,g.config.fixSize.height+30))
a.logo:setVisible(not g.SDKUtil.getAppleReviewState()or g.isGreenPack)
a.logo:setScale(0.8)
a:addChild(a.logo)
g.util:adapterNodePosition(a.logo,true)
end
function _randomByTable(a,b)
local c=nil
local d=math.random(1,#b)
c=b[d]
return c,d
end
function _resetHero(a,b)
g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")
a._panel=g.baseJsonUI:new("UI_recruit_goodHero")
a:addWidget(a._panel)
a._panel:setPosition(ccp(0,30))
a._bg=a._panel:getUIByName("Image_bg")
a._bg:setVisible(false)
a._panel_hero=a._panel:getUIByName("Panel_hero")
a._tfd_des=a._panel:getUIByName("Label_heroDes")
a._img_skill=a._panel:getUIByName("Image_icon")
a._icon_size_w=a._img_skill:getSize().width
a._tfd_skillname=a._panel:getUIByName("Label_skillName")
a._tfd_skill_des=a._panel:getUIByName("Label_skillDes")
a._tfd_hero_name=a._panel:getUIByName("Label_name")
a._panel_country=a._panel:getUIByName("Panel_country")
a._panel_quality=a._panel:getUIByName("Label_qualificationNum")
a.img_lineL=a._panel:getUIByName("Image_pointL")
a.img_lineR=a._panel:getUIByName("Image_pointR")
a.img_line=a._panel:getUIByName("Image_line")
a._tfd_des2=a._panel:getUIByName("Label_heroDes2")
a._panel:getUIByName("Image_bg"):setZOrder(0)
a._panel:getUIByName("Panel_2"):setZOrder(30)
a.scaleFlag=1
if a._type==true then
a.scaleFlag=-1
end
a._template_id=b
a._loadingReader=g.databaseManager.loadingReader:getRowById(b)
a:showHeroInfo()
a:playHero()
end
function _initLoadingArmature(a)
if true then return end
g.uiEffectUtil:playArmature(LOADING_ARMATURE_URL,LOADING_ARMATURE_URL,ccp(568,67),1,a._layout:getUIByName("Panel_bottom"))
end
function showHeroInfo(a)
a.hero_reader=g.databaseManager.heroReader:getInfoById(a._template_id)
local b=tonumber(a.hero_reader.country)
a._hero_motion_id=a.hero_reader.motion_id
local c=a.hero_reader.name
local d=a.hero_reader.init_quality
local e=a.hero_reader.brief
local f=ccc3(g.qualityColourConst.getColourByQualityId(d))
local h=g.qualityColourConst.getColorNameById(d)
a._panel_quality:setText(a.hero_reader.qualification)
a.img_lineL:setPosition(ccp(a.img_lineL:getPositionX(),a.img_lineL:getPositionY()))
a._tfd_des2:setPosition(ccp(a._tfd_des2:getPositionX(),a._tfd_des2:getPositionY()))
a._tfd_des2:setText(a.hero_reader.des)
a.img_line:setPosition(ccp(a.img_line:getPositionX(),a.img_line:getPositionY()))
a._tfd_des:setText(a.hero_reader.brief)
a.img_lineR:setPosition(ccp(a.img_lineR:getPositionX(),a.img_lineR:getPositionY()))
a._tfd_hero_name:setText(a.hero_reader.name)
a._tfd_hero_name:setColor(f)
a._tfd_hero_name:setPosition(ccp(a._tfd_hero_name:getPositionX(),a._tfd_hero_name:getPositionY()))
local i=a._tfd_hero_name:getContentSize().width
if not a.hero_reader.angry_atk then
Logger.showFatal("英雄数据中angry_atk的值为空，Id是"..a.hero_reader.id.."，名字是："..a.hero_reader.name)
end
a.Icon_skill=a:_creatSkillIcon(a.hero_reader.angry_atk)
a._img_skill:addChild(a.Icon_skill)
a._tfd_skillname:setText(a.Icon_skill.record.name)
a._tfd_skillname:setPosition(ccp(a._tfd_skillname:getPositionX(),a._tfd_skillname:getPositionY()))
a._tfd_skill_des:setText(a:getSkillDes(a.Icon_skill.record))
a.countryIcon=BaseCountryIcon:new()
a.countryIcon:setAnchorPoint(ccp(0,0))
a.countryIcon:setScale(0.6)
a._panel_country:addChild(a.countryIcon)
a.countryIcon:setIdOf3Icon(a.hero_reader.country)
a.career_icon=g.util:createBigCareerImg(a.hero_reader.career)
a.career_icon:setPosition(ccp(0,15))
a.career_icon:setAnchorPoint(ccp(0,0))
g.util.addLabelStrokeHex(a._tfd_hero_name,"000000")
g.util.addLabelStrokeHex(a._tfd_des,"000000")
g.util.addLabelStrokeHex(a._tfd_skillname,"000000")
g.util.addLabelStrokeHex(a._tfd_des2,"000000")
g.util.addLabelStrokeHex(a._panel_quality,"000000")
g.util.addLabelStrokeHex(a._tfd_skill_des,"000000")
end
function getSkillDes(a,b)
local c=#b["des_replace"]
local d=b["short_des"]
for e,f in ipairs(b["des_replace"])do
local g=a:getSkillValue(f,b["id"])
local h="%[data"..e.."%]"
if d~=nil then
d=string.gsub(d,h,g)
end
end
return d
end
function getSkillValue(a,b,c)
local d="function fun(level,hero_level,hero_progress_level) local data %s return data end return fun"
d=string.format(d,b)
local e=loadstring(d)()
if(a.heroInfo)then
return e(a.heroInfo:getSkillLevel(c),a.heroInfo["level"],a.heroInfo["evolve_level"])
else
return e(1,1,0)
end
end
function playHero(a)
local function b()
local b=string.format("%s%s.png",g.resPathConst.GameImage,a._loadingReader["body"])
a.heroIcon=ImageView:create()
a.heroIcon:setAnchorPoint(CCPoint(0.5,0))
a.heroIcon:loadTexture(b)
a.heroIcon:setScale(a._loadingReader["scale"])
a.heroIcon:setPosition(CCPoint(a._loadingReader["pic_offset"][1],a._loadingReader["pic_offset"][2]))
a._panel_hero:addChild(a.heroIcon)
end
if a._loadingReader["hero_id"]then
local c=g.databaseManager.heroReader:getRowById(a._loadingReader["hero_id"])
if c.lh_id then
a.heroIcon=g.spineSpriteManager:getLihuiSprite(c.lh_id)
a._panel_hero:addChild(a.heroIcon)
a.heroIcon:setScale(a._loadingReader["scale"])
a.heroIcon:setPosition(CCPoint(a._loadingReader["pic_offset"][1],a._loadingReader["pic_offset"][2]))
a.heroIcon:getSprite():pause()
else
b()
end
else
b()
end
end
function _creatSkillIcon(a,b)
local c=BaseSkillIcon:new()
c:setSkillId(b,a._icon_size_w)
return c
end
function _resetTips(a,b)
a:_clearRichText()
local c=g.databaseManager.tipsReader:getRowById(b)
local d=g.richTextUtil
local e,f=d:hypertextToTable(c.tips)
f=f or{}
if f.fontSize==nil then f.fontSize=22 end
if f.color==nil then f.color=ccc3(0xFF,0xFF,0xFF)end
a._tipsRT=d:createRichTextFromTable(e,nil,f)
a._tipsRT:setAnchorPoint(ccp(0.5,0.5))
a._tipsLbl:getParent():addChild(a._tipsRT)
a._tipsRT:setPosition(ccp(a._tipsLbl:getPosition()))
end
function _clearRichText(a)
if a and a._tipsRT then
a._tipsRT:removeFromParentAndCleanup(true)
a._tipsRT=nil
end
end
function _refreshProgress(a)
a._progressLbl:setText(string.format("%d%%",a._bar:getPercent()))
end
function _clearScheduler(a)
if a._schedulerId and a._schedulerId~=-1 then g.timerManager:removeTimer(a._schedulerId)end
a._schedulerId=nil
end
function dispose(a)
if a.heroIcon.class_name=="LihuiSprite"then
a.heroIcon:dispose()
a.heroIcon=nil
end
a._bar:dispose()
a:_clearScheduler()
a:_clearBg()
a:_clearRichText()
a:removeRes()
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/recuit")
a.logo=nil
super.dispose(a)
end
function _initBg(a)
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(g.config.designSize);
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(230)
a:addWidget(a._rootLayout);
a._rootLayout:setZOrder(-1);
g.util:adapterNodePosition(a._rootLayout,false)
g.selfAdaptationBgUtil.setLayoutScaleX(a._rootLayout)
end
function _clearBg(a)
if a._rootLayout then
a._rootLayout=nil
end
end
function addProgressArm(a)
local b
a._progressBarArm=CCArmature:create(PROGRESS_BAR_ARM)
b=a._progressBarArm:getAnimation()
b:play(PROGRESS_BAR_ARM)
a._progressBar=Layout:create()
a._progressBar:setTouchEnabled(false)
a._progressBar:addNode(a._progressBarArm)
a._lightImgArm=CCArmature:create(PROGRESS_LIGHT_ARM)
b=a._lightImgArm:getAnimation()
b:play(PROGRESS_LIGHT_ARM)
a._lightImg=Layout:create()
a._lightImg:setTouchEnabled(false)
a._lightImg:addNode(a._lightImgArm)
a._lightImgArm:setPosition(ccp(-10,0))
a._bar=CustomProgressBar:new(a._progressBar,a._lightImg,700,25)
a._bar:setPosition(ccp(-350,-13))
a._progressImg:addChild(a._bar)
a._bar:motionProgress(4,0,99)
a:_initLoadingArmature()
end
function loadRes(a)
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,PROGRESS_BAR_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,PROGRESS_LIGHT_ARM))
end
function removeRes(a)
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,PROGRESS_BAR_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,PROGRESS_LIGHT_ARM))
end
