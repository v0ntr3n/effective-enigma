module(..., seeall("ui.BaseListViewCell"), package.seeall)
HeadIcon = require("ui.headIcon.headIcon")
SuperMapMapProxy = require("game.modules.superMapEmper.mapView.mapProxy.SuperMapMapProxy")
function dispose(self)
  self:_removeHeadImage()
  super.dispose(self)
end
function ctor(self)
  super.ctor(self)
  self._proxy = SuperMapMapProxy:ins()
  self:initLayout()
end
function initLayout(self)
  self.panel = g.baseJsonUI:new("UI_clanContend_click_build_cell2_2")
  self:addChild(self.panel)
  self.Image_tishi = self.panel:getUIByName("Image_tishi")
  self.Image_tx = self.panel:getUIByName("Image_tx")
  self.Label_geren_name = self.panel:getUIByName("Label_geren_name")
  self.Label_juntuan_name = self.panel:getUIByName("Label_juntuan_name")
  self.Label_zhanli_num = self.panel:getUIByName("Label_zhanli_num")
  self.Label_tili_num = self.panel:getUIByName("Label_tili_num")
  self.Image_zhuangtai = self.panel:getUIByName("Image_zhuangtai")
  self.Image_zhuangtai2 = self.panel:getUIByName("Image_zhuangtai2")
  self.Button_fight = self.panel:getUIByName("Button_fight")
  self.Label_tips = self.panel:getUIByName("Label_tips")
  self.Image_jem = self.panel:getUIByName("Image_jem")
  self.panel:addEvent(self:createTabEvent())
  self.panel:addTouchBeginSoundMap(self:createTabSound())
end
function createTabEvent(self)
  local tab = {}
  tab["Button_fight"] = function(...)
    local cb = function()
      g.util:shader(self.Button_fight, 1, true)
      sendNotification(g.superMapEmperConst.CC_NOTE_GOTO_BATTLE_LIST)
    end
    self._proxy:sendChallenge(self.userInfo.BaseUserInfo.Uid, self.userInfo.BattleType, cb)
  end
  return tab
end
function createTabSound(self)
  local t = {}
  t["Button_fight"] = g.soundConst.SOUND_UI_NORMAL_CLICK
  return t
end
function setData(self, data, index)
  super.setData(self, data, index)
  self.buildInfo = data.buildInfo
  self.userInfo = data.user
  self.userData = g.mainData.superMapEmperMapData.userData
  self.selfInfo = self.userData:getSelfInfo()
  self.guildsData = g.mainData.superMapEmperMapData.guildsData
  self.Image_tishi:setVisible(self.userInfo.BaseUserInfo.Uid == self.selfInfo.BaseUserInfo.Uid)
  self:setHeadImage(self.userInfo.BaseUserInfo)
  local userName = string.format("%s.s%s", self.userInfo.BaseUserInfo.RoleName, self.userInfo.BaseUserInfo.ServerId % 10000)
  self.Label_geren_name:setText(userName)
  local guildName = self.guildsData:getGuildInfoById(self.userInfo.BaseUserInfo.GuildId).GuildName
  self.Label_juntuan_name:setText(guildName)
  self.Label_zhanli_num:setText(g.util.dealNumToWanStr(self.userInfo.BaseUserInfo.Power))
  self.Label_tili_num:setText(self.userInfo.BaseUserWarInfo.Energy)
  self.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(self.userInfo.BaseUserInfo.Quality)))
  if self.userInfo.BaseUserWarInfo.GemNum > 0 then
    self.Image_jem:setVisible(true)
  else
    self.Image_jem:setVisible(false)
  end
  self:setBtnState(self.userInfo.BaseUserInfo, self.userInfo.BaseUserWarInfo)
  self:setUserState()
end
function setBtnState(self, BaseUserInfo, BaseUserWarInfo)
  self.Button_fight:setVisible(false)
  self.Label_tips:setVisible(false)
  local selfUid = self.selfInfo.BaseUserInfo.Uid
  local otherUid = BaseUserInfo.Uid
  if self.selfInfo.BaseUserInfo.Uid == BaseUserInfo.Uid then
    return
  end
  if self.selfInfo.BaseUserInfo.GuildId == BaseUserInfo.GuildId then
    self.Label_tips:setVisible(true)
  else
    self.Button_fight:setVisible(true)
    if self.selfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId == self.buildInfo.BuildId and not self.buildInfo:checkUserIsFight(otherUid) and not self.buildInfo:checkUserIsFight(selfUid) and BaseUserWarInfo.State == g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and self.selfInfo.BaseUserWarInfo.State == g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
      self.Button_fight:setTouchEnabled(true)
      g.util:shader(self.Button_fight, 0, true)
    else
      self.Button_fight:setTouchEnabled(false)
      g.util:shader(self.Button_fight, 1, true)
    end
  end
end
function setUserState(self)
  if self.userInfo.BaseUserWarInfo.State == g.superMapConst.EGuildWarUserState.GWUS_MARCH then
    self.Image_zhuangtai:setVisible(true)
    self.Image_zhuangtai2:setVisible(false)
  elseif self.buildInfo:checkUserIsFight(self.userInfo.BaseUserInfo.Uid) then
    self.Image_zhuangtai:setVisible(false)
    self.Image_zhuangtai2:setVisible(true)
  else
    self.Image_zhuangtai:setVisible(false)
    self.Image_zhuangtai2:setVisible(false)
  end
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
