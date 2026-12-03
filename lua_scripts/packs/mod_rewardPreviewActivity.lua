local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/rewardPreviewActivity/ActivityRewardPreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardPreviewItemCell=_RM"rewardPreviewActivity.ActivityRewardPreviewItemCell"
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_activity_festival_fireworks_recordCell")
a:addChild(a._panel)
a._des=a._panel:getUIByName("Label_des2")
a._listView=a._panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,70,10,1,70,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
end
function setData(a,b)
local c=b.reward
if b._rewardFunc then
c=b._rewardFunc(b)
end
a._listViewAdapter:resetData(c)
local d=b.des
if b._desFunc then
d=b._desFunc(b)
end
a._des:setText(d)
end
function _cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("RewardPreviewItemCell")
if d~=nil then
return d
end
d=RewardPreviewItemCell:new()
d:setCellType("RewardPreviewItemCell")
return d
end end)
_R("game/modules/rewardPreviewActivity/ActivityRewardPreviewItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a:setSize(CCSize(70,70))end
_B(_M,"setData",2792)
function createIcon(a,b)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
end end)
_R("game/modules/rewardPreviewActivity/ActivityRewardPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardPreviewCell=_RM"rewardPreviewActivity.ActivityRewardPreviewCell"
_B(_M,"ctor",3755)
function getName(a)return g.panelNameConst.activityRewardPreviewPanel end
function initLayout(a,b)
a._panel=g.baseJsonUI:new("UI_activity_festival_fireworks_record")
a:addWidget(a._panel)
a._title=a._panel:getUIByName("Label_title")
a._title:setText(b.title or lang("ui_9"))
a._listView=a._panel:getUIByName("ListView_rewards")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,120,5,1,570,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
end
_B(_M,"_cellCreater",4089)
function _initData(a,b)
local c=clone(b.data)
for d,e in ipairs(c)do
e._rewardFunc=b.rewardFunc
e._desFunc=b.desFunc
end
a._listViewAdapter:resetData(c)
end
_B(_M,"dispose",224) end)
