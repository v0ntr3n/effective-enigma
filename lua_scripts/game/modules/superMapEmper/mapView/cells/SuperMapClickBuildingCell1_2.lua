---
-- @Author: shiyongchao
-- @Date: Jun 26, 2023
-- @module SuperMapClickBuildingCell1_2
module(... , seeall("ui.BaseListViewCell") , package.seeall)

LessTimeLabelAdapter = require("ui.LessTimeLabelAdapter")

HeadIcon = require("ui.headIcon.headIcon")

---
--@function [parent=SuperMapClickBuildingCell] ctor
--@param self
function ctor(self)
    super.ctor(self)
    self:initLayout()
end

---
--@function [parent=#SuperMapClickBuildingCell] initLayout
--@param self
function initLayout(self)
    self.panel = g.baseJsonUI:new("UI_clanContend_click_build_cell1_2")
    self:addChild(self.panel)
    self.Image_tishi_left = self.panel:getUIByName("Image_tishi_left")
    self.Image_tishi_right = self.panel:getUIByName("Image_tishi_right")
    self.Label_time = self.panel:getUIByName("Label_time")
    self.Image_right = self.panel:getUIByName("Image_right")
    self.Image_left = self.panel:getUIByName("Image_left")
    
end

---
--@function [parent=#SuperMapClickBuildingCell_1] setData
--@param self
function setData(self,data,index)
    super.setData(self,data,index)
    
    self.buildInfo = data.buildInfo
    self.doBattleBeginArmyDto = data.doBattleBeginArmyDto
    
    self.userData = g.mainData.superMapEmperMapData.userData
    self.selfInfo = self.userData:getSelfInfo()

    self.userData = g.mainData.superMapEmperMapData.userData
    self.leftUserData = self.userData:getUserData(self.doBattleBeginArmyDto.AtkUid)
    self:setHeadImageLeft()
    self.Image_tishi_left:setVisible(self.doBattleBeginArmyDto.AtkUid == self.selfInfo.BaseUserInfo.Uid)
    if not self.doBattleBeginArmyDto:isPvE() then
      self.rightUserData = self.userData:getUserData(self.doBattleBeginArmyDto.DefUid)
      self:setHeadImageRight()
      self.Image_tishi_right:setVisible(self.doBattleBeginArmyDto.DefUid == self.selfInfo.BaseUserInfo.Uid)
    else
       self:setCityHead()
       self.Image_tishi_right:setVisible(false)
    end

    if not self._timeLblAdapter then
      self._timeLblAdapter = LessTimeLabelAdapter:new() -- 活动结束时间。。
      self._timeLblAdapter:regInfo(self.Label_time,self._lessTimerChangeFunc, self, self._lessTimerComplete, self)
    end
    
    self:addTime()
end

---
--npc头像
--@function [parent=#SuperMapClickBuildingCell_1] setCityHead
--@param self
function setCityHead(self)
    self:_removeCityHead()
    local dbData = g.databaseManager.superMapEmperNpcReader:getRowById(self.doBattleBeginArmyDto.DefUid)
    self.head = ImageView:create()
    self.head:ignoreContentAdaptWithSize(false)
    self.head:setAnchorPoint(CCPoint(0.5,0.5))
    self.head:setSize(CCSizeMake(65,65))
    local uHeadPath = string.format("%sclanContend/%s.png",g.resPathConst.UiSource,dbData["resource"])
    self.head:loadTexture(uHeadPath)
    self.Image_right:addChild(self.head)
end

---
--@function [parent=#SuperMapClickBuildingCell_1] _removeCityHead
--@param self
function _removeCityHead(self)
  if self.head then
    self.head:removeFromParentAndCleanup(true)
    self.head = nil
  end
end

---
--@function [parent=#SuperMapClickBuildingCell_2] setHeadImageLeft
--@param self
function setHeadImageLeft(self)
    self:_removeHeadImage()

    local data = self.leftUserData.BaseUserInfo
    local utid = data.UtID
    local quality = data.Quality
    local dress_id = data.DressID
    local avatar_id = data.AvatarID or 0
    local title_id = data.TitleID

    self.headImage = HeadIcon:new()
    local t_data = {
        utid = utid,
        size = 66,
        quality = quality,
        fashionId = dress_id,
        frameId = avatar_id,
        title_id = 0,
    }
    self.headImage:setData(t_data)
    self.Image_left:addChild(self.headImage)
end

---
--@function [parent=#SuperMapClickBuildingCell_1] setHeadImageRight
--@param self
function setHeadImageRight(self)
    self:_removeHeadImage2()
    
    local data = self.rightUserData.BaseUserInfo
    local utid = data.UtID
    local quality = data.Quality
    local dress_id = data.DressID
    local avatar_id = data.AvatarID or 0
    local title_id = data.TitleID

    self.headImage2 = HeadIcon:new()
    local t_data = {
        utid = utid,
        size = 66,
        quality = quality,
        fashionId = dress_id,
        frameId = avatar_id,
        title_id = 0,
    }
    self.headImage2:setData(t_data)
    self.Image_right:addChild(self.headImage2)
end

---
--@function [parent=#SuperMapClickBuildingCell_1] _removeHeadImage
--@param self
function _removeHeadImage(self)
    if self.headImage then
        self.headImage:removeFromParentAndCleanup(true)
        self.headImage = nil
    end
end

---
--@function [parent=#SuperMapClickBuildingCell_1] _removeHeadImage2
--@param self
function _removeHeadImage2(self)
     if self.headImage2 then
        self.headImage2:removeFromParentAndCleanup(true)
        self.headImage2 = nil
    end
end

---
--@function [parent=#SuperMapClickBuildingCell] addTime
--@param self
function addTime(self)
    if self._timeLblAdapter then
      local configReader = g.databaseManager.clanContendEmperReader:getRowById(1)
      local nowTime = g.timeManager:getServerTime()
      local needTime = configReader.attackBuild_time
      local reduice_time = self.doBattleBeginArmyDto.BeginTime + needTime - nowTime
      self.Label_time:setText(g.timeUtil:getTimeString(reduice_time))
      self._timeLblAdapter:setLessTime(reduice_time)
    end
end

---
--@function [parent=#SuperMapClickBuildingCell] _lessTimerChangeFunc
--@param self
function _lessTimerChangeFunc(self,sec)
    return g.timeUtil:getTimeString(sec)
end

---
--@function [parent=#SuperMapClickBuildingCell] _lessTimerComplete
--@param self
function _lessTimerComplete(self)
    self:removeTime()
end

---
--@function [parent=#SuperMapClickBuildingCell] removeTime
--@param self
function removeTime(self)
    if self._timeLblAdapter then 
      self._timeLblAdapter:dispose() 
      self._timeLblAdapter = nil 
    end
end

---
--@function [parent=#SuperMapClickBuildingCell_1] dispose
--@param self
function dispose(self)
    self:removeTime()
    self:_removeHeadImage()
    self:_removeHeadImage2()
    super.dispose(self)
end