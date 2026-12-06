------
-- @Title: ShopAutoSellProxy
-- @Package scripts.game.game_TM.modules_TM.shop.shopAutoSell.ShopAutoSellProxy
-- @Description: 自动售卖的数据代理类
-- @author zyl
-- @date 2015年2月6日 下午5:47:08
--

---
--@type ShopAutoSellProxy
--@extends scripts.core.BaseProxy#BaseProxy
module(... , seeall("core.BaseProxy") , package.seeall)

---
--
--@field [parent=#ShopAutoSellProxy] sellGoodsTb
sellGoodsTb = nil

---
--
--@field [parent=#ShopAutoSellProxy] sellGoodsTmpMap
sellGoodsTmpMap = nil

---
--卖店后获得的总钱数
--@field [parent=#ShopAutoSellProxy] sellGetAllMoney
sellGetAllMoney = nil

_ins = nil
---
-- 单例
-- @function [parent=#ShopAutoSellProxy] ins
-- @param self
function ins(self)
    _ins = _ins or self:new()
    return _ins
end

---
-- 初始化
-- @function [parent=#ShopAutoSellProxy] ctor
-- @param self
function ctor(self)
  super.ctor(self)
  self.sellGoodsTb = {}
  self.sellGoodsTmpMap = {}
  self.sellGetAllMoney = 0
end

--- 模块的数据请求 方法名
-- 获取商品数据
-- @function [parent=#ShopAutoSellProxy] sellGoodsmethodName
-- @param self
function sellGoodsmethodName(self)
    return g.netConst.CS_BAG_SELL_ITEM
end

---
-- @function [parent=#ShopAutoSellProxy] parseDataToTmp
-- @param self
function parseDataToTmp(self , data)
  for key, var in ipairs(data) do
     if self.sellGoodsTmpMap[var.templateId] == nil then
        self.sellGoodsTmpMap[var.templateId] = {}
        self.sellGoodsTmpMap[var.templateId] = var.num
     else
        self.sellGoodsTmpMap[var.templateId] = self.sellGoodsTmpMap[var.templateId] + var.num
     end
     self.sellGetAllMoney = self.sellGetAllMoney + var.dbItem.count * var.num
  end
end

---
-- 转换出售cmd接口要用的数据格式
-- @function [parent=#ShopAutoSellProxy] getSendCmdTb
-- @param self
function getSendCmdTb(self)
   local cmd_tb = {}
   for key, value in ipairs(self.sellGoodsTb) do
   	  local args = {}
      args[0] = value.gid
      args[1] = value.id
      args[2] = value.num
      table.insert(cmd_tb,args)
   end
   return cmd_tb
end

---
-- 出售物品
-- @function [parent=#ShopAutoSellProxy] sellGoods
-- @param self
function sellGoods(self , cmd_args)
  --{args} 0-gid  1-id 2-num
  g.network:sendMsg(self:sellGoodsmethodName(),function (ret,args) self:onSellGoods(ret,args)   end,{ cmd_args })
end

---
-- 出售物品的回调
-- @function [parent=#ShopAutoSellProxy] onSellGoods
-- @param self
function onSellGoods(self,ret)
  Logger.showTrace("onSellGoods",ret)
  if ret == "ok" then
     sendNotification(g.shopConst.NOTE_SHOP_SELL,self.sellGetAllMoney)
  end
end

---
-- @function [parent=#ShopAutoSellProxy] getTmpItemNum
-- @param self
function getTmpItemNum(self)
  local ItemNum = 0
	for tmpid, num in pairs(self.sellGoodsTmpMap) do
		ItemNum = ItemNum + 1
	end
	return ItemNum
end

---
--
-- @function [parent=#ShopAutoSellProxy] resetData
-- @param self
function resetData(self)
	self.sellGoodsTb = {}
  self.sellGoodsTmpMap = {}
  self.sellGetAllMoney = 0
end
