module(...,seeall("game.modules.loading.BaseLoading"),package.seeall)CustomProgressBar=require("ui.progressBar.CustomProgressBar")
RaffleNewHeroItem=require("game.modules.raffle.RaffleNewHeroItem")BaseSkillIcon=require("game.struct.icon.BaseSkillIcon")
BaseCountryIcon=require("game.struct.icon.BaseCountryIcon")LabelTyperDecorate=require("ui.LabelTyperDecorate")
ARM_PATH="common/"PROGRESS_BAR_ARM="loadingjindutiaoTX"PROGRESS_LIGHT_ARM="loadingjindutiaoTX_guangbiao"
LOADING_ARMATURE_URL="loading"
function hide(self)self._bar:setPercent(100)if self._rootLayout and not tolua.isnull(self._rootLayout)then
self._rootLayout:setTouchEnabled(false)end if not tolua.isnull(self)and self.setTouchEnabled then self:setTouchEnabled(false)
end local delay=CCDelayTime:create(1/60)local cb=CCCallFunc:create(function()super.hide(self)end)self:runAction(CCSequence:createWithTwoActions(delay,cb))
end function initContent(self)super.initContent(self)self:loadRes()self:_initBg()self._allLoadingIds=g.databaseManager.loadingReader:getAllIds()
self:_resetHero(self:_randomByTable(self._allLoadingIds))self._scheduler=CCDirector:sharedDirector():getScheduler()
self._layout=g.baseJsonUI:new("UI_login_loading")self:addChild(self._layout)self._progressLbl=self._layout:getUIByName("Label_rate")
self._progressImg=self._layout:getUIByName("Image_progressBg")g.util.addLabelStroke(self._progressLbl,ccc3(0,0,0))
self:addProgressArm()self._schedulerId=g.timerManager:addTimer(1/30,function(...)self:_refreshProgress()end)
self._allTipIds=g.databaseManager.tipsReader:getAllIds()self._tipsLbl=self._layout:getUIByName("Label_hint")
self._tipsLbl:setText("")self:_resetTips(self:_randomByTable(self._allTipIds))g.util.addLabelStrokeHex(self._progressLbl,"000000")
local logoPath=g.resPathConst.PublicSource.."icon/public_icon_loadinglogo.png"if g.isGreenPack then
logoPath=g.resPathConst.PublicSource.."icon/public_icon_loadinglogo_green.png"end self.logo=ImageView:create()
self.logo:setAnchorPoint(CCPoint(1,1));self.logo:loadTexture(logoPath)self.logo:setPosition(ccp(g.config.fixSize.width,g.config.fixSize.height+30))
self.logo:setVisible(not g.SDKUtil.getAppleReviewState()or g.isGreenPack)self.logo:setScale(0.8)self:addChild(self.logo)
g.util:adapterNodePosition(self.logo,true)end
function _randomByTable(self,tb)local id=nil local index=math.random(1,#tb)id=tb[index]return id,index
end function _resetHero(self,id)g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")self._panel=g.baseJsonUI:new("UI_recruit_goodHero")
self:addWidget(self._panel)self._panel:setPosition(ccp(0,30))self._bg=self._panel:getUIByName("Image_bg")
self._bg:setVisible(false)self._panel_hero=self._panel:getUIByName("Panel_hero")self._tfd_des=self._panel:getUIByName("Label_heroDes")
self._img_skill=self._panel:getUIByName("Image_icon")self._icon_size_w=self._img_skill:getSize().width
self._tfd_skillname=self._panel:getUIByName("Label_skillName")self._tfd_skill_des=self._panel:getUIByName("Label_skillDes")
self._tfd_hero_name=self._panel:getUIByName("Label_name")self._panel_country=self._panel:getUIByName("Panel_country")
self._panel_quality=self._panel:getUIByName("Label_qualificationNum")self.img_lineL=self._panel:getUIByName("Image_pointL")
self.img_lineR=self._panel:getUIByName("Image_pointR")self.img_line=self._panel:getUIByName("Image_line")
self._tfd_des2=self._panel:getUIByName("Label_heroDes2")self._panel:getUIByName("Image_bg"):setZOrder(0)
self._panel:getUIByName("Panel_2"):setZOrder(30)self.scaleFlag=1 if self._type==true then self.scaleFlag=-1
end self._template_id=id self._loadingReader=g.databaseManager.loadingReader:getRowById(id)self:showHeroInfo()
self:playHero()end function _initLoadingArmature(self)if true then return end g.uiEffectUtil:playArmature(LOADING_ARMATURE_URL,LOADING_ARMATURE_URL,ccp(568,67),1,self._layout:getUIByName("Panel_bottom"))
end local function _getMainHeroReader()local okTm,tmCtx=pcall(require,"core.TMContext")if okTm and type(tmCtx)=="table"and type(tmCtx.getMain)=="function"then
local mainDb=tmCtx.getMain("databaseManager")if type(mainDb)=="table"and mainDb.heroReader~=nil then
return mainDb.heroReader end end local ok,mainCls=pcall(require,"game.manager.DatabaseManager")if ok and type(mainCls)=="table"and type(mainCls.ins)=="function"then
local okIns,mainDb=pcall(mainCls.ins,mainCls)if okIns and type(mainDb)=="table"and mainDb.heroReader~=nil then
return mainDb.heroReader end end return nil end local function _readerHasId(reader,id)if type(reader.getAllIds)=="function"then
local okIds,ids=pcall(reader.getAllIds,reader)if okIds and type(ids)=="table"then local numId=tonumber(id)
for i=1,#ids do local v=ids[i]if v==id or(numId~=nil and tonumber(v)==numId)then return true end end
return false end end if type(reader.checkHasId)=="function"then local okHas,has=pcall(reader.checkHasId,reader,id)
return okHas and has==true end return true end local function _lookupHeroInfo(id,useRowById)if id==nil then
return nil end local reader=g.databaseManager and g.databaseManager.heroReader or nil if reader~=nil and _readerHasId(reader,id)then
local fn=useRowById and reader.getRowById or reader.getInfoById if type(fn)=="function"then local ok,row=pcall(fn,reader,id)
if ok and type(row)=="table"then return row end end end local mainReader=_getMainHeroReader()if mainReader~=nil and mainReader~=reader then
local fn=useRowById and mainReader.getRowById or mainReader.getInfoById if type(fn)=="function"then local ok,row=pcall(fn,mainReader,id)
if ok and type(row)=="table"then return row end end end return nil end
function showHeroInfo(self)self.hero_reader=_lookupHeroInfo(self._template_id,false)if type(self.hero_reader)~="table"then
return end local country=tonumber(self.hero_reader.country)self._hero_motion_id=self.hero_reader.motion_id
local name=self.hero_reader.name local quality=self.hero_reader.init_quality local brief=self.hero_reader.brief
local color=ccc3(g.qualityColourConst.getColourByQualityId(quality))local color_name=g.qualityColourConst.getColorNameById(quality)
self._panel_quality:setText(self.hero_reader.qualification)self.img_lineL:setPosition(ccp(self.img_lineL:getPositionX(),self.img_lineL:getPositionY()))
self._tfd_des2:setPosition(ccp(self._tfd_des2:getPositionX(),self._tfd_des2:getPositionY()))self._tfd_des2:setText(self.hero_reader.des)
self.img_line:setPosition(ccp(self.img_line:getPositionX(),self.img_line:getPositionY()))self._tfd_des:setText(self.hero_reader.brief)
self.img_lineR:setPosition(ccp(self.img_lineR:getPositionX(),self.img_lineR:getPositionY()))self._tfd_hero_name:setText(self.hero_reader.name)
self._tfd_hero_name:setColor(color)self._tfd_hero_name:setPosition(ccp(self._tfd_hero_name:getPositionX(),self._tfd_hero_name:getPositionY()))
local len=self._tfd_hero_name:getContentSize().width if not self.hero_reader.angry_atk then Logger.showFatal("英雄数据中angry_atk的值为空，Id是"..self.hero_reader.id.."，名字是："..self.hero_reader.name)
end self.Icon_skill=self:_creatSkillIcon(self.hero_reader.angry_atk)self._img_skill:addChild(self.Icon_skill)
self._tfd_skillname:setText(self.Icon_skill.record.name)self._tfd_skillname:setPosition(ccp(self._tfd_skillname:getPositionX(),self._tfd_skillname:getPositionY()))
self._tfd_skill_des:setText(self:getSkillDes(self.Icon_skill.record))self.countryIcon=BaseCountryIcon:new()
self.countryIcon:setAnchorPoint(ccp(0,0))self.countryIcon:setScale(0.6)self._panel_country:addChild(self.countryIcon)
self.countryIcon:setIdOf3Icon(self.hero_reader.country)self.career_icon=g.util:createBigCareerImg(self.hero_reader.career)
self.career_icon:setPosition(ccp(0,15))self.career_icon:setAnchorPoint(ccp(0,0))g.util.addLabelStrokeHex(self._tfd_hero_name,"000000")
g.util.addLabelStrokeHex(self._tfd_des,"000000")g.util.addLabelStrokeHex(self._tfd_skillname,"000000")g.util.addLabelStrokeHex(self._tfd_des2,"000000")
g.util.addLabelStrokeHex(self._panel_quality,"000000")g.util.addLabelStrokeHex(self._tfd_skill_des,"000000")
end function getSkillDes(self,record)local lenth=#record["des_replace"]local des=record["short_des"]for index,str in ipairs(record["des_replace"])do
local value=self:getSkillValue(str,record["id"])local pattern="%[data"..index.."%]"if des~=nil then des=string.gsub(des,pattern,value)
end end return des end function getSkillValue(self,str,skill_id)local s="function fun(level,hero_level,hero_progress_level) local data %s return data end return fun"
s=string.format(s,str)local fun=loadstring(s)()if(self.heroInfo)then return fun(self.heroInfo:getSkillLevel(skill_id),self.heroInfo["level"],self.heroInfo["evolve_level"])
else return fun(1,1,0)end end
function playHero(self)local function addImg()local heroIconPath=string.format("%s%s.png",g.resPathConst.GameImage,self._loadingReader["body"])
self.heroIcon=ImageView:create()self.heroIcon:setAnchorPoint(CCPoint(0.5,0))self.heroIcon:loadTexture(heroIconPath)
self.heroIcon:setScale(self._loadingReader["scale"])self.heroIcon:setPosition(CCPoint(self._loadingReader["pic_offset"][1],self._loadingReader["pic_offset"][2]))
self._panel_hero:addChild(self.heroIcon)end if self._loadingReader and self._loadingReader["hero_id"]then
local heroInfo=_lookupHeroInfo(self._loadingReader["hero_id"],true)if type(heroInfo)=="table"and heroInfo.lh_id then
self.heroIcon=g.spineSpriteManager:getLihuiSprite(heroInfo.lh_id)self._panel_hero:addChild(self.heroIcon)
self.heroIcon:setScale(self._loadingReader["scale"])self.heroIcon:setPosition(CCPoint(self._loadingReader["pic_offset"][1],self._loadingReader["pic_offset"][2]))
local _sp=self.heroIcon:getSprite()if _sp then _sp:pause()end else addImg()end else addImg()end end
function _creatSkillIcon(self,id)local icon=BaseSkillIcon:new()icon:setSkillId(id,self._icon_size_w)
return icon end function _resetTips(self,id)self:_clearRichText()local temp=g.databaseManager.tipsReader:getRowById(id)
local richTextUtil=g.richTextUtil local tb,tipsTb=richTextUtil:hypertextToTable(temp.tips)tipsTb=tipsTb or{}
if tipsTb.fontSize==nil then tipsTb.fontSize=22 end if tipsTb.color==nil then tipsTb.color=ccc3(0xFF,0xFF,0xFF)end
self._tipsRT=richTextUtil:createRichTextFromTable(tb,nil,tipsTb)self._tipsRT:setAnchorPoint(ccp(0.5,0.5))
self._tipsLbl:getParent():addChild(self._tipsRT)self._tipsRT:setPosition(ccp(self._tipsLbl:getPosition()))
end function _clearRichText(self)if self and self._tipsRT then self._tipsRT:removeFromParentAndCleanup(true)
self._tipsRT=nil end end function _refreshProgress(self)self._progressLbl:setText(string.format("%d%%",self._bar:getPercent()))
end function _clearScheduler(self)if self._schedulerId and self._schedulerId~=-1 then g.timerManager:removeTimer(self._schedulerId)end
self._schedulerId=nil end function dispose(self)if self.heroIcon and self.heroIcon.class_name=="LihuiSprite"then self.heroIcon:dispose()
self.heroIcon=nil end self._bar:dispose()self:_clearScheduler()self:_clearBg()self:_clearRichText()self:removeRes()
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/recuit")self.logo=nil super.dispose(self)end
function _initBg(self)if self._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end self._rootLayout=Layout:create()
self._rootLayout:setSize(g.config.designSize);self._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
self._rootLayout:setBackGroundColor(ccc3(0,0,0))self._rootLayout:setTouchEnabled(true)self._rootLayout:setBackGroundColorOpacity(230)
self:addWidget(self._rootLayout);self._rootLayout:setZOrder(-1);g.util:adapterNodePosition(self._rootLayout,false)
g.selfAdaptationBgUtil.setLayoutScaleX(self._rootLayout)end
function _clearBg(self)if self._rootLayout then self._rootLayout=nil end end
function addProgressArm(self)local temp self._progressBarArm=CCArmature:create(PROGRESS_BAR_ARM)temp=self._progressBarArm:getAnimation()
temp:play(PROGRESS_BAR_ARM)self._progressBar=Layout:create()self._progressBar:setTouchEnabled(false)self._progressBar:addNode(self._progressBarArm)
self._lightImgArm=CCArmature:create(PROGRESS_LIGHT_ARM)temp=self._lightImgArm:getAnimation()temp:play(PROGRESS_LIGHT_ARM)
self._lightImg=Layout:create()self._lightImg:setTouchEnabled(false)self._lightImg:addNode(self._lightImgArm)
self._lightImgArm:setPosition(ccp(-10,0))self._bar=CustomProgressBar:new(self._progressBar,self._lightImg,700,25)
self._bar:setPosition(ccp(-350,-13))self._progressImg:addChild(self._bar)self._bar:motionProgress(4,0,99)
self:_initLoadingArmature()end
function loadRes(self)g.assetManager:loadRes(string.format("%s%s",ARM_PATH,PROGRESS_BAR_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,PROGRESS_LIGHT_ARM))
end function removeRes(self)g.assetManager:removeRes(string.format("%s%s",ARM_PATH,PROGRESS_BAR_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,PROGRESS_LIGHT_ARM))
end
