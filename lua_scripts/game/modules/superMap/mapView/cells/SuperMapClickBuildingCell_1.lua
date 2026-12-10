module(..., seeall("ui.BaseListViewCell"), package.seeall)
LessTimeLabelAdapter = require("ui.LessTimeLabelAdapter")
HeadIcon = require("ui.headIcon.headIcon")
function ctor(self)
  super.ctor(self)
  self:initLayout()
end
_layoutName = "UI_clanContend_click_build_cell1"
function _getMainData(self)
  return g.mainData
end
function _getDatabaseManager(self)
  return g.databaseManager
end
function initLayout(self)
  self.panel = g.baseJsonUI:new(self._layoutName)
  self:addChild(self.panel)
  self.Image_tishi_left = self.panel:getUIByName("Image_tishi_left")
  self.Image_tishi_right = self.panel:getUIByName("Image_tishi_right")
  self.Label_time = self.panel:getUIByName("Label_time")
  self.Image_right = self.panel:getUIByName("Image_right")
  self.Image_left = self.panel:getUIByName("Image_left")
end
function setData(self, data, index)
  super.setData(self, data, index)
  self.buildInfo = data.buildInfo
  self.doBattleBeginArmyDto = data.doBattleBeginArmyDto
  self.userData = self:_getMainData().superMapMapData.userData
  self.selfInfo = self.userData:getSelfInfo()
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
    self._timeLblAdapter = LessTimeLabelAdapter:new()
    self._timeLblAdapter:regInfo(self.Label_time, self._lessTimerChangeFunc, self, self._lessTimerComplete, self)
  end
  self:addTime()
end
function setCityHead(self)
  self:_removeCityHead()
  local dbData = self:_getDatabaseManager().superMapCityReader:getRowById(self.buildInfo.BuildId)
  self.head = ImageView:create()
  self.head:ignoreContentAdaptWithSize(false)
  self.head:setAnchorPoint(CCPoint(0.5, 0.5))
  self.head:setSize(CCSizeMake(65, 65))
  local uHeadPath = string.format("%sclanContend/%s.png", g.resPathConst.UiSource, dbData["cityHead"])
  self.head:loadTexture(uHeadPath)
  self.Image_right:addChild(self.head)
end
function _removeCityHead(self)
  if self.head then
    self.head:removeFromParentAndCleanup(true)
    self.head = nil
  end
end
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
    title_id = 0
  }
  self.headImage:setData(t_data)
  self.Image_left:addChild(self.headImage)
end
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
    title_id = 0
  }
  self.headImage2:setData(t_data)
  self.Image_right:addChild(self.headImage2)
end
function _removeHeadImage(self)
  if self.headImage then
    self.headImage:removeFromParentAndCleanup(true)
    self.headImage = nil
  end
end
function _removeHeadImage2(self)
  if self.headImage2 then
    self.headImage2:removeFromParentAndCleanup(true)
    self.headImage2 = nil
  end
end
function addTime(self)
  if self._timeLblAdapter then
    local configReader = self:_getDatabaseManager().clanContendReader:getRowById(1)
    local nowTime = g.timeManager:getServerTime()
    local needTime = configReader.attackBuild_time
    local reduice_time = self.doBattleBeginArmyDto.BeginTime + needTime - nowTime
    self.Label_time:setText(g.timeUtil:getTimeString(reduice_time))
    self._timeLblAdapter:setLessTime(reduice_time)
  end
end
function _lessTimerChangeFunc(self, sec)
  return g.timeUtil:getTimeString(sec)
end
function _lessTimerComplete(self)
  self:removeTime()
end
function removeTime(self)
  if self._timeLblAdapter then
    self._timeLblAdapter:dispose()
    self._timeLblAdapter = nil
  end
end
function dispose(self)
  self:removeTime()
  self:_removeHeadImage()
  self:_removeHeadImage2()
  super.dispose(self)
end
