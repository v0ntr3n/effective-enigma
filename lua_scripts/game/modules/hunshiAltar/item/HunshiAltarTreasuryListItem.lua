---
-- @Author: shiyongchao
-- @Date: Oct 11, 2023
-- @module HunshiAltarTreasuryListItem
module( ... , seeall("ui.BasePanel") , package.seeall)

HunshiAltarTreasuryListItemCell = require("game.modules.hunshiAltar.cell.HunshiAltarTreasuryListItemCell")

ListViewWithBaseCellAdapter = require("ui.ListViewWithBaseCellAdapter")
---
--@function [parent=HunshiAltarTreasuryListItem] ctor
--@param self
function ctor(self,options, arg)
	super.ctor(self)
	self:initLayout()
	self:setOutSideClose(true,true)
end

---
--@function [parent=#HunshiAltarTreasuryListItem] initLayout
--@param self
function initLayout(self)
	self.panel =  g.baseJsonUI:new("UI_hunshi_altar_treasury_list")
  self:addChild(self.panel)
  
  self.ListView_show = self.panel:getUIByName("ListView_show")
  
  self._listViewAdapter = ListViewWithBaseCellAdapter:new()
  self._listViewAdapter:regUI(self.ListView_show, HunshiAltarTreasuryListItemCell, 25, 5, 1, 168, 0)
end

---
--@function [parent=#HunshiAltarTreasuryListItem] setData
--@param self
function setData(self,data)
	local listDatas = data
  self._listViewAdapter:resetData(listDatas)
end


---
--@function [parent=#HunshiAltarTreasuryListItem] setPos
--@param self
function setPos(self,pos)
	self.panel:setPosition(pos)
end

function close(self)
  self:dispose()
end

---
--@function [parent=#HunshiAltarTreasuryListItem] dispose
--@param self
function dispose(self)
  self:removeFromParentAndCleanup(true)
   super.dispose(self)
end
