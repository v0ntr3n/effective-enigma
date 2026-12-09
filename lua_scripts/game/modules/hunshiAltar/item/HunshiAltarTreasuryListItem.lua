module(..., seeall("ui.BasePanel"), package.seeall)
HunshiAltarTreasuryListItemCell = require("game.modules.hunshiAltar.cell.HunshiAltarTreasuryListItemCell")
ListViewWithBaseCellAdapter = require("ui.ListViewWithBaseCellAdapter")
function ctor(self, options, arg)
  super.ctor(self)
  self:initLayout()
  self:setOutSideClose(true, true)
end
function initLayout(self)
  self.panel = g.baseJsonUI:new("UI_hunshi_altar_treasury_list")
  self:addChild(self.panel)
  self.ListView_show = self.panel:getUIByName("ListView_show")
  self._listViewAdapter = ListViewWithBaseCellAdapter:new()
  self._listViewAdapter:regUI(self.ListView_show, HunshiAltarTreasuryListItemCell, 25, 5, 1, 168, 0)
end
function setData(self, data)
  local listDatas = data
  self._listViewAdapter:resetData(listDatas)
end
function setPos(self, pos)
  self.panel:setPosition(pos)
end
function close(self)
  self:dispose()
end
function dispose(self)
  self:removeFromParentAndCleanup(true)
  super.dispose(self)
end
