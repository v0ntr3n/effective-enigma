local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RU=
_P.ru _R("game/modules/levelReward/LevelRewardItem",function()return function(...)module(...,seeall("ui.BaseUI"),package.
seeall)UIEffectUtil=require("ui.UIEffectUtil")function ctor(self)self:initLayout()end function initLayout(self)self.panel=g.
baseJsonUI:new("UI_levelUp_level")self:addChild(self.panel)self.label_name=self.panel:getUIByName("Label_message")self.
label_last=self.panel:getUIByName("Label_last")self.label_cur=self.panel:getUIByName("Label_cur")self.Image_arrow=self.panel:
getUIByName("Image_arrow")self.Image_up=self.panel:getUIByName("Image_up")self.Image_up:setVisible(false)local colShiftX=75
for _,node in ipairs({self.label_last,self.Image_arrow,self.label_cur,self.Image_up})do if node and node.getPositionX and
node.setPositionX then node:setPositionX(node:getPositionX()+colShiftX)end end end function setData(self,data)self.label_name
:setText(data["name"])self.label_last:setText(data["last"])self.label_cur:setText(data["cur"])if self.label_name and self.
label_last and self.label_name.getContentSize and self.label_last.getPositionX then local nameX=self.label_name:getPositionX(
)local lastX=self.label_last:getPositionX()local lastAnc=self.label_last.getAnchorPoint and self.label_last:getAnchorPoint()
or{x=0.5}local lastW=self.label_last.getContentSize and self.label_last:getContentSize().width or 0 local lastLeft=lastX-
lastW*(lastAnc.x or 0.5)local availW=lastLeft-nameX-16 local nameW=self.label_name:getContentSize().width if availW>40 and
nameW>availW then self.label_name:setScale(availW/nameW)end end self:startMotion()end function startMotion(self)local d=0
UIEffectUtil:playFadeInAndMoveTo(self.label_name,1,14+d,-200,0)UIEffectUtil:playFadeIn(self.Image_arrow,14,21+d)UIEffectUtil:
playScaleToAndFadeIn(self.label_cur,18,29+d,0.1,1)end function playFloat(self)self.Image_up:setVisible(true)UIEffectUtil:
playFloat(self.Image_up,ccp(0,10),ccp(0,-10),1)end function dispose(self)self.panel=nil end end end,true)_R(
"game/modules/levelReward/LevelRewardPanel",function()return function(...)module(...,seeall("ui.BasePanel"),package.seeall)
LevelRewardItem=require("game.modules.levelReward.LevelRewardItem")UIEffectUtil=require("ui.UIEffectUtil")jueseshengjiTX_up=
"common/jueseshengjiTX_up"jueseshengjiTX_down="common/jueseshengjiTX_down"function ctor(self,options,lv)if not lv then super.ctor(self,options)self:abortCtor()return end self.curlv=lv local
tab=g.databaseManager.levelRewardReader:getRowById(self.curlv)if not tab then super.ctor(self,options)self:abortCtor()return end self.reward=tab["reward"]self.rewardBrief=tab["reward_brief"]
self.man_offset=tab["man_offset"]self.woman_offset=tab["woman_offset"]self:loadRes()g.assetManager:addSpriteFrameByName(
"levelup")super.ctor(self,options) if not lv then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self:addTransparentBlock()self:setBlackBg(false)self.isSelfOpen=true self:initLayout()g.
SDKUtil.sendInformationToPlatform("2")g.SDKUtil.userDismiss()end function loadRes(self)g.assetManager:loadRes(
jueseshengjiTX_up)g.assetManager:loadRes(jueseshengjiTX_down)end function removeRes(self)g.assetManager:removeRes(
jueseshengjiTX_up)g.assetManager:removeRes(jueseshengjiTX_down)end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_levelUp_main")self:addWidget(self.panel)self.panel_light=self.panel:getUIByName("Panel_light")self.panel_title=self.panel
:getUIByName("Panel_title")self.img_bg=self.panel:getUIByName("Image_levelBg")self.pl_title=self.panel:getUIByName(
"Panel_title")self.pl_lh=self.panel:getUIByName("Panel_cut")local dress_id=tonumber(g.mainData.userdata.dress_id)local record
=(dress_id and dress_id>0)and g.databaseManager.fashionReader:getRowById(dress_id)or nil local lihuiid=record and record[
"lihui_id"]and record["lihui_id"][g.mainData.userdata.sex]if not lihuiid then local hero_reader=g.databaseManager.heroReader:
getInfoById(g.mainData.userdata.utid)lihuiid=hero_reader and hero_reader["lh_id"]end local pos=self.woman_offset if g.
mainData.userdata.sex==1 then pos=self.man_offset end if lihuiid then self.armature=g.spineSpriteManager:getLihuiSprite(
lihuiid)self.pl_lh:addChild(self.armature)self.armature:setPosition(ccp(pos[1],pos[2]))self.armature:setScale(1.2)end self:
setData()self:startMotion()g.guideManager:register(self)AudioEngine.playEffectByID(g.soundConst.SOUND_USER_LV_UP)g.
guideUIManager:hideLockAndFrame(false)end function setData(self)end function setRewardList(self)self.items={}local
reward_brief=self.rewardBrief local max=4 local len=#reward_brief local index=0 local fn=nil fn=function()index=index+1 if
len<index then for index,item in ipairs(self.items)do item:playFloat()end self:setReward()self:setOutSideClose(true,true)if g
._autoCopyEnabled then g.util:performWithDelay(self,function()if g._autoCopyEnabled and self and(not(tolua and tolua.isnull
and tolua.isnull(self)))then self:close()end end,0.6)end return end local item=LevelRewardItem:new()self:addChild(item)self.
items[index]=item local data=nil if index<3 then data={name=reward_brief[index][1],last=reward_brief[index][2],cur=
reward_brief[index][3]}else local idx=index-2 local lastNum=g.priceIconFactory:getValueByType(self.reward[idx][1])local
curNum=lastNum+self.reward[idx][3]data={name=reward_brief[index],last=lastNum,cur=curNum}end item:setData(data)local y=45*(
max-(index-1))+40 item:setPosition(ccp(285,y))g.util:performWithDelay(self.img_bg,fn,7/60)end fn()end function setReward(self
)g.rewardManager:addRewardsByFixTb(self.reward,false)end function startMotion(self)local data={}data.type=g.modelConst.
MT_NORMALEFFECT data.motion_id="jueseshengjiTX_up"data.path="common/"self.effect=g.actionDisplayManager:getActionSprite(data)
self.pl_title:addNode(self.effect)self.effect:play()UIEffectUtil:playArmature("jueseshengjiTX_down",nil,ccp(0,0),10,self.
panel_light)UIEffectUtil:playFadeIn(self.pl_lh,10,12)UIEffectUtil:playScaleToAndFadeIn(self.img_bg,39-15,53-15,0.1,1)local
callback=function()AudioEngine.playEffectByID(414)self:setRewardList()end g.util:performWithDelay(self.img_bg,callback,40/60)
end function close(self)g.guideUIManager:hideLockAndFrame(true)g.guideManager:nextStep(self._guideDto)g.levelRewardManager:
functionOpenPanel()sendNotification(g.noteConst.LEVEL_UP_PANEL_CLOSE)super.close(self)end function getName(self)return g.
panelNameConst.levelRewardPanel end function dispose(self)if self.effect then self.effect:dispose()self.effect=nil end if
self.armature then self.armature:dispose()self.armature=nil end g.assetManager:removeSpriteFrameByName("levelup")self:
removeRes()g.guideManager:unregister(self)self.panel=nil super.dispose(self)end function getGuideName(self)return
"LevelRewardPanel"end function guideProcess(self,guideDto)self._guideDto=guideDto end function guideClear(self)self._guideDto
=nil end end end,true)
