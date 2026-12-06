---
-- @Author: shiyongchao
-- @Date: Oct 11, 2023
-- @module HunshiAltarSmallItemCell
module( ... , seeall("ui.BaseListViewCell") , package.seeall)

---
--@function [parent=HunshiAltarSmallItemCell] ctor
--@param self
function ctor(self)
	super.ctor(self)
	
end

---
--@function [parent=#HunshiAltarSmallItemCell] setData
--@param self
function setData(self,data,index)
  self:createIcon(data)
end

--- 
-- @function [parent=#HunshiAltarSmallItemCell] createIcon
-- @param self
function createIcon(self,data)
  if self._icon == nil then
    self._icon = g.priceIconFactory:createIconByTable(data, g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
    self:addChild(self._icon)
    self._icon:setPosition(ccp(0,5))
  else
    self._icon:removeFromParentAndCleanup(true)
    self._icon = nil
    self:createIcon(data)
  end
end