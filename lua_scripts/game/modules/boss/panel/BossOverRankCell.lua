-- @Author: shiyongchao
-- @Date: 2016年11月14日

---
--
-- @type BossOverRankCell
module(... , seeall("ui.BaseListViewCell") , package.seeall)


---
--@function [parent=#BossOverRankCell] ctor
--@param self
function ctor(self)
	super.ctor(self)
	self.rankIconArray = {"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
	self:initlayout()
end

---
--@function [parent=#BossOverRankCell] initlayout
--@param self
function initlayout(self)
	self.panel = g.baseJsonUI:new("UI_boss_account_cell")
  self:addChild(self.panel)
  
  self.Image_ranking = self.panel:getUIByName("Image_ranking")
  self.Label_ranking_4 = self.panel:getUIByName("Label_ranking_4")
  self.Label_name = self.panel:getUIByName("Label_name")
  self.Label_fighting = self.panel:getUIByName("Label_fighting")
  self.Label_hurt = self.panel:getUIByName("Label_hurt")
  self.Panel_head = self.panel:getUIByName("Panel_head")
  
  self.Label_des_2 = self.panel:getUIByName("Label__des2")
  self.Image_des = self.panel:getUIByName("Image_des")
end

---
--@function [parent=#BossOverRankCell] setData
--@param self
function setData(self,data)
	super.setData(self,data)
	self.Label_name:setText(data[1])
	self.Label_fighting:setText(data[4])
	self.cellType = data[7]
	local damage = tonumber(data[3] or 0)
	if self.cellType and self.cellType == 1 then
	   self.Label_hurt:setText(string.format("(%s)",g.util.dealNumToWanStr(damage)))
	else
	   self.Label_hurt:setText(string.format(lang("boss_30"),g.util.dealNumToWanStr(damage)))
	end
	local quality = data[2] or 2
	self.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(tonumber(quality))))
	
	local image = g.priceIconFactory:createIconById(g.priceTypeConst.HERO, data[5], 1, g.priceTypeConst.TYPE_, false, g.priceTypeConst.TIPS_TYPE_NONE)
  self.Panel_head:addChild(image)
 
	if data[6] > 3 then
	 self.Image_ranking:setVisible(false)
	 self.Label_ranking_4:setVisible(true)
	 self.Label_ranking_4:setText(data[6])
	else
	 local iconTexturePath = self:getRankIconPath(self.rankIconArray[data[6]])
    self.Image_ranking:loadTexture(iconTexturePath)
    self.Image_ranking:setVisible(true)
    self.Label_ranking_4:setVisible(false)
	end
end


--- 
-- @function [parent=#RanklistBaseContentCell] getRankIconPath
-- @param self
function getRankIconPath(self,textureName)
    return string.format("%s%s.png",g.resPathConst.PublicSourceIcon,textureName)  
end

---
--@function [parent=#BossOverRankCell] dispose
--@param self
function dispose(self)
	super.dispose(self)
end