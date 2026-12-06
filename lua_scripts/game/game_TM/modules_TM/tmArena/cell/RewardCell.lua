--! @FileName: 'RewardCell.lua'
--! @Author:chengxuefeng
--! @Pwd:''
--! @Date: ''
--! @brief: ''

module(..., seeall("game.modules.activity.actVip.ActivityVipItem"), package.seeall)

function ctor(self)
    super.ctor(self)
end

--! @brief 创建Icon
function createIcon(self, data)
    if self._icon == nil then
        self._icon = g.priceIconFactory_TM:createIconByTable(data, g.priceTypeConst.TYPE_3, true, g.priceTypeConst.TIPS_TYPE_CLICK, false, true)
        self:addChild(self._icon)
        self._icon:setPosition(ccp(10, 0))

        if self._icon.setNumFontSize then
            self._icon:setNumFontSize(14)
        end
    else
        self._icon:removeFromParentAndCleanup(true)
        self._icon = nil
        self:createIcon(data)
    end
end
