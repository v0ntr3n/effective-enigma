--! @FileName: SuperMapClickBuildingNpcCell.lua
--! @Author:chengxuefeng
--! @Date: 2024-04-03 14:46:33
--! @brief: ''

module(... , seeall("ui.BaseListViewCell") , package.seeall)

HeadIcon = require("ui.headIcon.headIcon")
SuperMapMapProxy = require("game.modules.superMapEmper.mapView.mapProxy.SuperMapMapProxy")

---
--@function [parent=#SuperMapClickBuildingCell2_2] dispose
--@param self
function dispose(self)
  self:_removeHeadImage()
  super.dispose(self)
end

---
--@function [parent=SuperMapClickBuildingCell2_2] ctor
--@param self
function ctor(self)
  super.ctor(self)
  self._proxy = SuperMapMapProxy:ins()
  self:initLayout()
end

--@param self
function initLayout(self)
  self.panel = g.baseJsonUI:new("UI_clanContend_click_build_cell2_2_emper")
  self:addChild(self.panel)

  self.Image_zhuangtai2 = self.panel:getUIByName("Image_zhuangtai2")
  self.Button_fight = self.panel:getUIByName("Button_fight")
  self.Label_name = self.panel:getUIByName("Label_name")
  self.Label_des = self.panel:getUIByName("Label_des")
  self.Image_baozhu = self.panel:getUIByName("Image_baozhu")
  self.Label_baozhu = self.panel:getUIByName("Label_baozhu")
  self.Image_tx = self.panel:getUIByName("Image_icon")

  self.panel:addEvent(self:createTabEvent())
  self.panel:addTouchBeginSoundMap(self:createTabSound())
end

function createTabEvent(self)
	local tab = {}
    tab["Button_fight"] = function(...)
        -- local cb = function()
        --   g.util:shader(self.Button_fight, 1, true)
        --   sendNotification(g.superMapEmperConst.CC_NOTE_GOTO_BATTLE_LIST)
        -- end
        -- self._proxy:sendChallenge(self.userInfo.BaseUserInfo.Uid,self.userInfo.BattleType,cb)
    end
    return tab
end

function createTabSound(self)
	local t = {}
    t["Button_fight"] = g.soundConst.SOUND_UI_NORMAL_CLICK
  return t 
end

--@param self
function setData(self,data,index)
  super.setData(self,data,index)
  self.buildInfo = data.buildInfo
  self.npcInfoDto = data.user

  self.userData = g.mainData.superMapEmperMapData.userData
  self.selfInfo = self.userData:getSelfInfo()
  self.guildsData = g.mainData.superMapEmperMapData.guildsData
  
  self.Label_name:setText(self.npcInfoDto.dbData.npc_name)
  self.Label_des:setText(self.npcInfoDto.dbData.desc)
  -- -- 宝珠数量大于0显示
  if self.npcInfoDto.GemNum > 0 then
    self.Image_baozhu:setVisible(true)
    self.Label_baozhu:setText(self.npcInfoDto.GemNum)
  else
    self.Image_baozhu:setVisible(false)
  end

  -- self:setHeadImage()
  self:setBtnState()
  self:setUserState()
end

function setBtnState(self)
  local selfUid = self.selfInfo.BaseUserInfo.Uid

  if self.selfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId == self.buildInfo.BuildId 
  and self.selfInfo.BaseUserWarInfo.State == g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK
  and not self.buildInfo:checkUserIsFight(selfUid)
  and not self.buildInfo:checkUserIsFight(self.npcInfoDto.Uid) then
    self.Button_fight:setTouchEnabled(true)
    g.util:shader(self.Button_fight, 0, true)
  else
    self.Button_fight:setTouchEnabled(false)
    g.util:shader(self.Button_fight, 1, true)
  end
end

function setUserState(self)
    if self.buildInfo:checkUserIsFight(self.npcInfoDto.Uid) then
      self.Image_zhuangtai2:setVisible(true)
    else
      self.Image_zhuangtai2:setVisible(false)
    end
end

--@param self
function _removeHeadImage(self)
  if self.headImage then
    self.headImage:removeFromParentAndCleanup(true)
    self.headImage = nil
  end
end

--@param self
function setHeadImage(self)
  local iconPath = string.format("%s%s%s.png", g.resPathConst.UiSource, "clanContend/", self.npcInfoDto.dbData.resource)
  self.Image_icon:loadTexture(iconPath)
end