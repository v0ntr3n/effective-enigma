module(..., seeall("core.BaseProxy"), package.seeall)
sellGoodsTb = nil
sellGoodsTmpMap = nil
sellGetAllMoney = nil
_ins = nil
function ins(self)
  _ins = _ins or self:new()
  return _ins
end
function ctor(self)
  super.ctor(self)
  self.sellGoodsTb = {}
  self.sellGoodsTmpMap = {}
  self.sellGetAllMoney = 0
end
function sellGoodsmethodName(self)
  return g.netConst.CS_BAG_SELL_ITEM
end
function parseDataToTmp(self, data)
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
function getSendCmdTb(self)
  local cmd_tb = {}
  for key, value in ipairs(self.sellGoodsTb) do
    local args = {}
    args[0] = value.gid
    args[1] = value.id
    args[2] = value.num
    table.insert(cmd_tb, args)
  end
  return cmd_tb
end
function sellGoods(self, cmd_args)
  g.network:sendMsg(self:sellGoodsmethodName(), function(ret, args)
    self:onSellGoods(ret, args)
  end, { cmd_args })
end
function onSellGoods(self, ret)
  Logger.showTrace("onSellGoods", ret)
  if ret == "ok" then
    sendNotification(g.shopConst.NOTE_SHOP_SELL, self.sellGetAllMoney)
  end
end
function getTmpItemNum(self)
  local ItemNum = 0
  for tmpid, num in pairs(self.sellGoodsTmpMap) do
    ItemNum = ItemNum + 1
  end
  return ItemNum
end
function resetData(self)
  self.sellGoodsTb = {}
  self.sellGoodsTmpMap = {}
  self.sellGetAllMoney = 0
end
