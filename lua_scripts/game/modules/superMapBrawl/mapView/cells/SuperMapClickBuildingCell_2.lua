---
-- @Author: shiyongchao
-- @Date: Jun 26, 2023
-- @module SuperMapClickBuildingCell_2
-- @desc: 第一版攻击/防守队列
module(... , seeall("ui.BaseListViewCell") , package.seeall)

HeadIcon = require("ui.headIcon.headIcon")

---
--@function [parent=#SuperMapClickBuildingCell_2] dispose
--@param self
function dispose(self)
  self:_removeHeadImage()
  super.dispose(self)
end

---
--@function [parent=SuperMapClickBuildingCell_2] ctor
--@param self
function ctor(self)
  super.ctor(self)
  self:initLayout()
end

---
--@function [parent=#SuperMapClickBuildingCell_2] initLayout
--@param self
function initLayout(self)
  self.panel = g.baseJsonUI:new("UI_clanContend_click_build_cell2")
  self:addChild(self.panel)
  
  self.Image_tishi = self.panel:getUIByName("Image_tishi")
  self.Image_tx = self.panel:getUIByName("Image_tx")
end


---
--@function [parent=#SuperMapClickBuildingCell_2] setData
--@param self
function setData(self,data,index)
  super.setData(self,data,index)
  self.buildInfo = data.buildInfo
  self.userInfo = data.user
  
  self.userData = g.mainData.superMapBrawlMapData.userData
  self.selfInfo = self.userData:getSelfInfo()
  self.Image_tishi:setVisible(self.userInfo.BaseUserInfo.Uid == self.selfInfo.BaseUserInfo.Uid)
  self:setHeadImage(self.userInfo.BaseUserInfo)
end

---
--@function [parent=#SuperMapClickBuildingCell_2] _removeHeadImage
--@param self
function _removeHeadImage(self)
  if self.headImage then
    self.headImage:removeFromParentAndCleanup(true)
    self.headImage = nil
  end
end

---
--@function [parent=#SuperMapClickBuildingCell_2] setHeadImage
--@param self
function setHeadImage(self,data)
    self:_removeHeadImage()
    self.headImage = HeadIcon:new()
    local t_data = {
        utid = data.UtID,
        size = 66,
        quality = data.Quality,
        fashionId = data.DressID,
        frameId = data.AvatarID or 0,
        title_id = 0,
    }
    self.headImage:setData(t_data)
    self.Image_tx:addChild(self.headImage)
end