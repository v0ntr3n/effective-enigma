module(...,seeall("lib.Class"),package.seeall)
AttrCalculateUtil=require("game.modules.heroFormation.AttrCalculateUtil")
function showFcTip(a)
g.mainData.userdata:updateFc()
g.fcChangeMotionItem:show()
end
function showLastFcTip(a)
g.fcChangeMotionItem:show()
end
function showAttrChange(a,b,c)
local d=AttrCalculateUtil:getShowAttrMap(c)
local e=AttrCalculateUtil:getAttrMapDis(b,d,c:getShowBaseAttr())
for f,h in ipairs(e)do
local i=""
local j=nil
if(h[2]>0)then
i="%s +%s"
else
i="%s %s"
j=ccc3(0xdc,0x37,0x37)
end
local k=string.format(i,g.databaseManager.affixReader:getAffixNameById(h[1]),g.databaseManager.affixReader:getShowValue(h[1],h[2]))
g.tipsManager:showTextTips(k,nil,nil,j)
end
end
function getHeroAttrChange(a,b,c)
local d=AttrCalculateUtil:getShowAttrMap(c)
local e=AttrCalculateUtil:getAttrMapDis(b,d,{1,4,5,9,32,33,55,56,94,95,96,97,2,3})
return e
end
