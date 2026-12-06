---
-- @Author: shiyongchao
-- @Date: Oct 10, 2023
-- @module HunshiAltarTreasuryCell
module( ... , seeall("ui.BaseListViewCell") , package.seeall)

LegionCrossServerConst = require("game.consts.LegionCrossServerConst")
HunshiAltarSmallItemCell = require("game.modules.hunshiAltar.cell.HunshiAltarSmallItemCell")
ListViewWithBaseCellAdapter = require("ui.ListViewWithBaseCellAdapter")

HunshiAltarTreasuryListItem = require("game.modules.hunshiAltar.item.HunshiAltarTreasuryListItem")

---
--@function [parent=HunshiAltarTreasuryCell] ctor
--@param self
function ctor(self)
	super.ctor(self)
	self:initLayout()
end

---
--@function [parent=#HunshiAltarTreasuryCell] initLayout
--@param self
function initLayout(self)
	self.panel =  g.baseJsonUI:new("UI_hunshi_altar_treasury_main_cell")
  self:addChild(self.panel)
  
  self.panel:addEvent(self:createEventTable())
  self.panel:addTouchBeginSoundMap(self:createTabSound()) 
  
  self.ListView_show = self.panel:getUIByName("ListView_show")
  self.Label_task1 = self.panel:getUIByName("Label_task1")
  self.Label_add_num1 = self.panel:getUIByName("Label_add_num1")
  self.Label_task2 = self.panel:getUIByName("Label_task2")
  self.Label_add_num_now = self.panel:getUIByName("Label_add_num_now")
  self.Label_add_num_limit = self.panel:getUIByName("Label_add_num_limit")
  
  self.Image_task1_dui = self.panel:getUIByName("Image_task1_dui")
  self.Image_task2_dui = self.panel:getUIByName("Image_task2_dui")
  self.Button_grant = self.panel:getUIByName("Button_grant")
  
  self.Label_now = self.panel:getUIByName("Label_now")
  self.Label_limit = self.panel:getUIByName("Label_limit")
  self.Button_view = self.panel:getUIByName("Button_view")
  
  self.Label_grant = self.panel:getUIByName("Label_grant")
  g.util.addLabelStrokeHex(self.Label_grant,"823d0f")
  
  self._listViewAdapter = ListViewWithBaseCellAdapter:new()
  self._listViewAdapter:regUI(self.ListView_show, HunshiAltarSmallItemCell, 80, 3, 1, 80, 0)
  
end

---
--@function [parent=#HunshiAltarTreasuryCell] setData
--@param self
function setData(self,data,index)
  super.setData(self,data,index)
  data["rewardInfo"] = data["rewardInfo"] or {}
  
  self.Label_task1:setText(data.db["rank_des"])
  self.Label_task2:setText(data.db["active_des"])
    
   if data["rank"] > 0 then
      self.Label_add_num1:setText(string.format(lang("armRecuit_5"),data["rank"]))
   else
      self.Label_add_num1:setText(lang("armRecuit_9"))
   end
  
  
  local num_now = g.mainData.legionCrossServerData.box_progress
  local num_limit = data.db["active"]
  
  self.Label_add_num_now:setText(num_now)
  self.Label_add_num_limit:setText(string.format("/%s",num_limit))
  
  
  local size = self.Label_add_num_now:getSize()
  self.Label_add_num_limit:setPositionX(size.width + 5)
  
  if num_now < num_limit then
      self.Label_add_num_now:setColor(ccc3(0xff,0,0))
  else
      self.Label_add_num_now:setColor(ccc3(0x27,0x87,0x0b))
  end
  
  local num = #data["rewardInfo"]
  self.Label_now:setText(num)
  self.Label_limit:setText(string.format("/%s",data.db["people_num"]))
  
	self._listViewAdapter:resetData(data.db["reward"])
	
	self:setTaskState()
	
	if num >= data.db["people_num"] then
	     self.Button_grant:setTouchEnabled(false)
       g.util:shader(self.Button_grant, 1, true)
	end
end

---
--@function [parent=#HunshiAltarTreasuryCell] setTaskState
--@param self
function setTaskState(self)
    self.isTask1 = self.data["rank"] > 0 and self.data["rank"] <= self.data.db["rank"]
    self.isTask2 = g.mainData.legionCrossServerData.box_progress >= self.data.db["active"]
    if self.isTask1 then
        self.Image_task1_dui:loadTexture(string.format("%s%spublic_baoku_dui.png", g.resPathConst.PublicSource,"icon/"))
    else
        self.Image_task1_dui:loadTexture(string.format("%s%spublic_baoku_cha.png", g.resPathConst.PublicSource,"icon/"))
    end
    
    if self.isTask2 then
        self.Image_task2_dui:loadTexture(string.format("%s%spublic_baoku_dui.png", g.resPathConst.PublicSource,"icon/"))
    else
        self.Image_task2_dui:loadTexture(string.format("%s%spublic_baoku_cha.png", g.resPathConst.PublicSource,"icon/"))
    end
    
    if self.isTask1 and self.isTask2 then
      self.Button_view:setVisible(true)
      self.Button_grant:setTouchEnabled(true)
       g.util:shader(self.Button_grant, 0, true)
    else
      self.Button_view:setVisible(false)
      self.Button_grant:setTouchEnabled(false)
       g.util:shader(self.Button_grant, 1, true)
    end
    
end

---
--@function [parent=#HunshiAltarTreasuryCell] updateProgress
--@param self
function updateProgress(self)
	local num_now = g.mainData.legionCrossServerData.box_progress
  self.Label_add_num_now:setText(num_now)
  local size = self.Label_add_num_now:getSize()
  self.Label_add_num_limit:setPositionX(size.width)
  local num_limit = self.data.db["active"]
  if num_now < num_limit then
      self.Label_add_num_now:setColor(ccc3(0xff,0,0))
  else
      self.Label_add_num_now:setColor(ccc3(0x27,0x87,0x0b))
  end
  
  self:setTaskState()
end

---
--@function [parent=#HunshiAltarTreasuryCell] createEventTable
--@param self
function createEventTable(self)
	local tab = {}
     tab["Button_grant"] = function() self:getReward() end
     tab["Button_view"] = function() self:viewReward() end
  return tab
end

---
--@function [parent=#HunshiAltarTreasuryCell] createTabSound
--@param self
function createTabSound(self)
	local tab = {}
     tab["Button_grant"] = g.soundConst.SOUND_UI_NORMAL_CLICK
     tab["Button_view"] = g.soundConst.SOUND_UI_NORMAL_CLICK
  return tab
end

---
--@function [parent=#HunshiAltarTreasuryCell] viewReward
--@param self
function viewReward(self)
	self.tips = HunshiAltarTreasuryListItem:new()
	self.posWorld = self.Button_view:convertToWorldSpace(ccp(g.layerManager.sceneLayer:getPositionX() - 215,g.layerManager.sceneLayer:getPositionY()))
	self.tips:setPos(self.posWorld)
	self.tips:setData(self.data["rewardInfo"])
	self.tips:setTouchPriority(g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ALERTLAYER))--设置触摸优先级
	g.layerManager.tipsLayer:addChild(self.tips)
end

---
--@function [parent=#HunshiAltarTreasuryCell] getReward
--@param self
function getReward(self)
  local member_type = g.mainData.legionCrossServerData:getGuildMemberType()
  
  if member_type == LegionCrossServerConst.LEADER or member_type == LegionCrossServerConst.VICE_LEADER then
       g.moduleManager.open(g.panelNameConst.hunshiAltarTreasuryMemberPanel,self.data)
  else
      g.alertSuspend:showAlert(lang("translate_4099"))
  end
	
end


---
--@function [parent=#HunshiAltarTreasuryCell] dispose
--@param self
function dispose(self)
	super.dispose(self)
end

