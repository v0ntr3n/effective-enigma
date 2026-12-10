module(..., seeall("ui.BaseListViewCell"), package.seeall)
HeadIcon = require("ui.headIcon.headIcon")
function dispose(self)
  self:_removeHeadImage()
  super.dispose(self)
end
function ctor(self)
  super.ctor(self)
  self:initLayout()
end
_layoutName = "UI_clanContend_click_build_cell2"
function _getMainData(self)
  return g.mainData
end
function initLayout(self)
  self.panel = g.baseJsonUI:new(self._layoutName)
  self:addChild(self.panel)
  self.Image_tishi = self.panel:getUIByName("Image_tishi")
  self.Image_tx = self.panel:getUIByName("Image_tx")
end
function setData(self, data, index)
  super.setData(self, data, index)
  self.buildInfo = data.buildInfo
  self.userInfo = data.user
  self.userData = self:_getMainData().superMapMapData.userData
  self.selfInfo = self.userData:getSelfInfo()
  self.Image_tishi:setVisible(self.userInfo.BaseUserInfo.Uid == self.selfInfo.BaseUserInfo.Uid)
  self:setHeadImage(self.userInfo.BaseUserInfo)
end
function _removeHeadImage(self)
  if self.headImage then
    self.headImage:removeFromParentAndCleanup(true)
    self.headImage = nil
  end
end
function setHeadImage(self, data)
  self:_removeHeadImage()
  self.headImage = HeadIcon:new()
  local t_data = {
    utid = data.UtID,
    size = 66,
    quality = data.Quality,
    fashionId = data.DressID,
    frameId = data.AvatarID or 0,
    title_id = 0
  }
  self.headImage:setData(t_data)
  self.Image_tx:addChild(self.headImage)
end
